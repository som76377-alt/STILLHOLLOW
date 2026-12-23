import { chromium } from "playwright";
import { fileURLToPath } from "node:url";
import path from "node:path";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const gameFile = path.join(root, "app", "src", "main", "assets", "index.html");
const screenshot = path.join(root, "build", "stillhollow-browser-smoke.png");
const browser = await chromium.launch({
  headless: true,
  args: [
    "--no-sandbox",
    "--enable-webgl",
    "--ignore-gpu-blocklist",
    "--use-gl=angle",
    "--use-angle=swiftshader"
  ]
});

try {
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
  const pageErrors = [];
  page.on("pageerror", error => pageErrors.push(error.stack || error.message));
  await page.goto("file://" + gameFile, { waitUntil: "load", timeout: 45000 });
  await page.waitForFunction(() => window.__STILLHOLLOW_READY === true, { timeout: 45000 });
  await page.waitForTimeout(1200);

  const state = await page.evaluate(() => {
    const canvas = document.querySelector("#game canvas");
    const game = window.__STILLHOLLOW_GAME;
    const scene = game?.scene?.getScene("meadow");
    return {
      canvasWidth: canvas?.width ?? 0,
      canvasHeight: canvas?.height ?? 0,
      cssWidth: canvas?.clientWidth ?? 0,
      cssHeight: canvas?.clientHeight ?? 0,
      gameWidth: game?.scale?.gameSize?.width ?? 0,
      gameHeight: game?.scale?.gameSize?.height ?? 0,
      sceneActive: Boolean(scene?.scene?.isActive()),
      displayObjects: scene?.children?.length ?? 0,
      bootVisible: Boolean(document.getElementById("boot"))
    };
  });

  if (pageErrors.length) throw new Error("Uncaught browser errors:\\n" + pageErrors.join("\\n"));
  if (!state.sceneActive) throw new Error("Meadow scene did not become active: " + JSON.stringify(state));
  if (state.canvasWidth < 640 || state.canvasHeight < 360) throw new Error("Canvas has invalid backing dimensions: " + JSON.stringify(state));
  if (state.cssWidth < 640 || state.cssHeight < 360) throw new Error("Canvas has invalid display dimensions: " + JSON.stringify(state));
  if (state.displayObjects < 1000) throw new Error("World did not create the expected meadow objects: " + JSON.stringify(state));
  if (state.bootVisible) throw new Error("Boot overlay remained visible after render: " + JSON.stringify(state));

  await page.screenshot({ path: screenshot });
  console.log("Rendered STILLHOLLOW successfully:", JSON.stringify(state));
  console.log("Screenshot:", screenshot);
} finally {
  await browser.close();
}
