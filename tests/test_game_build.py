import base64, json, re, unittest, zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
class GameBuildTests(unittest.TestCase):
    def test_embedded_game_has_all_shaded_sprites(self):
        html=(ROOT/"app/src/main/assets/index.html").read_text(encoding="utf-8")
        self.assertIn("Phaser 3.80.1 embedded",html)
        self.assertNotIn("cdn.jsdelivr.net/npm/phaser",html)
        self.assertIn("window.__showBootError",html)
        self.assertNotIn("__PHASER_RUNTIME__",html)
        self.assertIn("scale:{mode:Phaser.Scale.RESIZE,width:Math.max(1,window.innerWidth",html)
        self.assertNotIn('height:"100%"',html)
        self.assertIn('window.__STILLHOLLOW_READY=true',html)
        self.assertIn('this.game.events.once("postrender"',html)
        self.assertIn("Math.min(delta,34)/1000",html)
        self.assertIn("CHUNK_RADIUS=1",html)
        self.assertIn("walk_down",html)
        self.assertIn('this.hero=this.add.sprite(0,0,"hero")',html)
        self.assertNotIn('this.hero=this.add.image(0,0,"hero")',html)
        self.assertIn("this.hero.anims.stop()",html)
        ids=re.findall(r'"(\d+)":"data:image/png;base64,',html)
        self.assertEqual(len(ids),50)
        self.assertEqual(set(ids),{str(i) for i in range(52,102)})
    def test_android_apk_contains_single_game_file(self):
        apk=ROOT/"app/build/outputs/apk/debug/app-debug.apk"
        if not apk.exists(): self.skipTest("APK export not run in this test stage.")
        with zipfile.ZipFile(apk) as zf:
            game=zf.read("assets/index.html")
            self.assertGreater(len(game),500_000)
            self.assertIn(b"data:image/png;base64",game)
            self.assertIn(b"Kenney",game)
if __name__=="__main__": unittest.main()
