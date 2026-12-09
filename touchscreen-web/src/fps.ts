// Logs the frame rate for one second after each tap.
export function startFpsProbe() {
  window.addEventListener('pointerdown', () => {
    const start = performance.now();
    let frames = 0;
    const step = (now: number) => {
      frames++;
      if (now - start < 1000) requestAnimationFrame(step);
      else console.log(`fps ${Math.round((frames * 1000) / (now - start))}`);
    };
    requestAnimationFrame(step);
  });
}
