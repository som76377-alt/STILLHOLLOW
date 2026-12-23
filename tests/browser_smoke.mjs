import { chromium } from "playwright";
import { fileURLToPath } from "node:url";
import path from "node:path";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const gameFile = path.join(root, "app", "src", "main", "assets", "index.html");
const screenshot = path.join(root, "build", "stillhollow-browser-smoke.png");
const browser = await chromium.launch({
  headless: true,
  args: ["--no-sandbox", "--enable-webgl", "--ignore-gpu-blocklist", "--use-gl=angle", "--use-angle=swiftshader"]
});

try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
  const pageErrors = [];
  const consoleMessages = [];
  page.on("pageerror", error => pageErrors.push(error.stack || error.message));
  page.on("console", message => consoleMessages.push(message.type() + ": " + message.text()));
  page.on("requestfailed", request => consoleMessages.push("requestfailed: " + request.url() + " " + (request.failure()?.errorText || "")));

  await page.goto("file://" + gameFile, { waitUntil: "load", timeout: 45000 });
  let ready = false;
  try {
    await page.waitForFunction(
      () => window.__STILLHOLLOW_READY === true,
      null,
      { timeout: 45000, polling: 100 }
    );
    ready = true;
  } catch (_) {
    // Continue to collect state even when startup never reaches the first rendered frame.
  }
  await page.waitForTimeout(500);

  const state = await page.evaluate(() => {
    const canvas = document.querySelector("#game canvas");
    const game = window.__STILLHOLLOW_GAME;
    let scene = null;
    let sceneStatus = null;
    let childCount = 0;
    let cameraCount = 0;
    try {
      scene = game?.scene?.getScene("meadow") || null;
      sceneStatus = scene?.sys?.settings?.status ?? null;
      childCount = scene?.children?.length ?? 0;
      cameraCount = scene?.cameras?.cameras?.length ?? 0;
    } catch (_) {}
    return {
      ready: window.__STILLHOLLOW_READY === true,
      bootText: document.getElementById("boot")?.innerText ?? null,
      phaserType: typeof window.Phaser,
      phaserVersion: window.Phaser?.VERSION ?? null,
      gameExists: Boolean(game),
      gameBooted: game?.isBooted ?? null,
      loopRunning: game?.loop?.running ?? null,
      canvasExists: Boolean(canvas),
      canvasWidth: canvas?.width ?? 0,
      canvasHeight: canvas?.height ?? 0,
      cssWidth: canvas?.clientWidth ?? 0,
      cssHeight: canvas?.clientHeight ?? 0,
      gameWidth: game?.scale?.gameSize?.width ?? 0,
      gameHeight: game?.scale?.gameSize?.height ?? 0,
      sceneStatus,
      childCount,
      cameraCount
    };
  });

  if (ready && !pageErrors.length) {
    const physics = await page.evaluate(async () => {
      const scene = window.__STILLHOLLOW_GAME.scene.getScene("meadow");
      const clump = scene.swayers.find(item => Number.isFinite(item.baseScale));
      if (!clump) return { error: "No lightweight interactive grass clumps were created." };
      scene.player.u = clump.x / 128 + clump.y / 64;
      scene.player.v = clump.y / 64 - clump.x / 128;
      scene.player.vx = 150;
      scene.player.vy = 0;
      await new Promise(resolve => setTimeout(resolve, 240));
      const bentTrail = clump.trail;
      const bentScale = clump.obj.scaleY;
      scene.player.vx = 0;
      scene.player.vy = 0;
      await new Promise(resolve => setTimeout(resolve, 280));
      const releasedTrail = clump.trail;
      scene.player.u = 0;
      scene.player.v = 0;
      await new Promise(resolve => setTimeout(resolve, 500));
      return { bentTrail, releasedTrail, bentScale, baseScale: clump.baseScale, interactiveClumps: scene.swayers.length };
    });
    console.log("Grass interaction diagnostics:", JSON.stringify(physics));
    if (physics.error) throw new Error(physics.error);
    if (!(physics.bentTrail > 0.2 && physics.releasedTrail < physics.bentTrail && physics.bentScale < physics.baseScale * 0.99)) {
      throw new Error("Grass did not bend and recover as expected: " + JSON.stringify(physics));
    }
  }

  console.log("STILLHOLLOW startup diagnostics:", JSON.stringify(state));
  if (consoleMessages.length) console.log("Browser console:", consoleMessages.join("\\n"));
  if (pageErrors.length) console.log("Browser page errors:", pageErrors.join("\\n"));
  await page.screenshot({ path: screenshot });

  if (!ready) throw new Error("Game did not reach first render. Diagnostics and screenshot saved.");
  if (pageErrors.length) throw new Error("Uncaught browser errors: " + pageErrors.join("\\n"));
  if (state.sceneStatus !== 5 && state.sceneStatus !== "RUNNING") throw new Error("Meadow scene is not running: " + JSON.stringify(state));
  if (state.canvasWidth < 640 || state.canvasHeight < 360) throw new Error("Canvas backing dimensions invalid: " + JSON.stringify(state));
  if (state.cssWidth < 640 || state.cssHeight < 360) throw new Error("Canvas display dimensions invalid: " + JSON.stringify(state));
  if (state.childCount < 700) throw new Error("Expected meadow object population missing: " + JSON.stringify(state));
  if (state.bootText !== null) throw new Error("Boot overlay remained visible after render: " + JSON.stringify(state));

  console.log("Rendered STILLHOLLOW successfully.");
  console.log("Screenshot:", screenshot);
} finally {
  await browser.close();
}
