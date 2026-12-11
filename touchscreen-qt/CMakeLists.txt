# cmake -B build -DINTER_TTC=/path/to/Inter.ttc && cmake --build build
cmake_minimum_required(VERSION 3.21)
project(touchscreen-qt LANGUAGES CXX)

find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Quick)
qt_standard_project_setup(REQUIRES 6.8)

set(INTER_TTC "" CACHE FILEPATH "Inter.ttc, the font collection the UI is set in")

qt_add_executable(touchscreen-qt src/main.cpp)
target_compile_definitions(touchscreen-qt PRIVATE INTER_TTC="${INTER_TTC}")
target_link_libraries(touchscreen-qt PRIVATE Qt6::Gui Qt6::Quick)

set_source_files_properties(Store.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(touchscreen-qt
    URI Touchscreen
    QML_FILES
        Main.qml
        Screens.qml
        Store.qml
        Widgets.qml
    RESOURCES
        house/hotspots.json
        house/main-off_bath-off.png
        house/main-off_bath-on.png
        house/main-on_bath-off.png
        house/main-on_bath-on.png
)

install(TARGETS touchscreen-qt RUNTIME DESTINATION bin)
