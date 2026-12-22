# STILLHOLLOW

A calm, pixel-art study companion for Android. This first milestone establishes the visual shell, navigation, local records, a session timer, and a small sample quiz. Cloud sync and AI-generated quizzes are intentionally not faked; they will be added behind stable interfaces in later milestones.

## Architecture

- `scripts/app_root.gd` owns application navigation and the persistent shell.
- `scripts/screens/` contains independent screen modules.
- `scripts/components/` contains reusable presentation components.
- `scripts/ui/` contains shared styles and control factories.
- `scripts/core/save_store.gd` owns versioned local persistence.
- `scripts/core/session_clock.gd` owns session timing and recovery checkpoints.

Screens communicate with the application through signals. They do not write save files directly. The save store owns the schema and migration point, so screen redesigns do not require data-format changes.

## Build

Open with Godot 4.8 stable. Android export preset: **Android**. The GitHub Actions workflow runs a headless project import and smoke test, then exports a debug APK for ARM64.

## Current milestone boundaries

- Local-only storage; no Supabase connection yet.
- The quiz screen contains a small sample challenge; AI question generation is not yet connected.
- Session checkpoints are saved locally. Test actual Android background/resume behaviour before treating the timer as production-grade.
- Device testing is **UNVERIFIED** until installed and exercised on physical Android hardware.

## License

Project code is provided for this repository. Art is drawn procedurally in the project and uses no third-party game assets.
