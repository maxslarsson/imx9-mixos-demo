// Runs in a window on a desktop, or on linuxfb's DRM dumb buffers on the board.
#include <QFile>
#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QPainter>
#include <QQmlApplicationEngine>
#include <QQuickImageProvider>
#include <QQuickWindow>

#include <algorithm>
#include <vector>

// LVGL's box shadow as an alpha mask: a rounded rect blurred twice with a box half the shadow's width, then cut out
// under the shape it belongs to, which sits `dy` above the shadow. The id is "width,height,radius,shadow,dy", and
// the mask's top left is at (-(shadow / 2 + 1), dy - (shadow / 2 + 1)) from the shape's.
class ShadowProvider : public QQuickImageProvider
{
public:
    ShadowProvider() : QQuickImageProvider(QQuickImageProvider::Image) {}

    QImage requestImage(const QString &id, QSize *size, const QSize &) override
    {
        const QStringList args = id.split(u',');
        const int w = args.value(0).toInt(), h = args.value(1).toInt(), r = args.value(2).toInt();
        const int box = args.value(3).toInt() / 2, dy = args.value(4).toInt();
        const int pad = box + 1;

        QImage mask(w + 2 * pad, h + 2 * pad, QImage::Format_Alpha8);
        mask.fill(0);
        const auto paint = [&mask](const QRectF &rect, int radius, QPainter::CompositionMode mode) {
            QPainter painter(&mask);
            painter.setRenderHint(QPainter::Antialiasing);
            painter.setCompositionMode(mode);
            painter.setPen(Qt::NoPen);
            painter.setBrush(Qt::black);
            painter.drawRoundedRect(rect, radius, radius);
        };

        paint(QRectF(pad, pad, w, h), r, QPainter::CompositionMode_SourceOver);
        uchar *bits = mask.bits();
        for (int pass = 0; pass < 2; pass++) {
            for (int y = 0; y < mask.height(); y++) {
                blur(bits + y * mask.bytesPerLine(), mask.width(), 1, box);
            }
            for (int x = 0; x < mask.width(); x++) {
                blur(bits + x, mask.height(), mask.bytesPerLine(), box);
            }
        }
        paint(QRectF(pad + 1, pad - dy + 1, w - 2, h - 2), std::min(r, (std::min(w, h) - 2) / 2),
              QPainter::CompositionMode_DestinationOut);

        *size = mask.size();
        return mask.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    }

private:
    // Averages each of n values, `stride` apart, with its neighbours in a window `box` wide.
    static void blur(uchar *values, int n, qsizetype stride, int box)
    {
        std::vector<int> sums(n + 1);
        for (int i = 0; i < n; i++) {
            sums[i + 1] = sums[i] + values[i * stride];
        }
        for (int i = 0; i < n; i++) {
            const int from = std::clamp(i - box / 2, 0, n), to = std::clamp(i - box / 2 + box, 0, n);
            values[i * stride] = (sums[to] - sums[from]) / box;
        }
    }
};

int main(int argc, char *argv[])
{
    // The i.MX93 has no GPU, so Qt Quick paints with QPainter on every platform.
    QQuickWindow::setGraphicsApi(QSGRendererInterface::Software);
    QGuiApplication app(argc, argv);

    if (QFontDatabase::addApplicationFont(QStringLiteral(INTER_TTC)) < 0) {
        qWarning("cannot load %s", INTER_TTC);
    }
    QGuiApplication::setFont(QFont(QStringLiteral("Inter")));

    // Circle centres as fractions of the house render.
    QFile hotspots(QStringLiteral(":/qt/qml/Touchscreen/house/hotspots.json"));
    if (!hotspots.open(QIODevice::ReadOnly)) {
        qFatal("hotspots.json is missing from the resources");
    }

    QQmlApplicationEngine engine;
    engine.addImageProvider(QStringLiteral("shadow"), new ShadowProvider);
    engine.setInitialProperties({{"hotspotCentres", QJsonDocument::fromJson(hotspots.readAll()).toVariant()}});
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); },
                     Qt::QueuedConnection);
    engine.loadFromModule("Touchscreen", "Main");
    return app.exec();
}
