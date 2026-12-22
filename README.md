# ERTMS Swipe Learning — Android APK cloud build

This project includes a GitHub Actions workflow that builds an Android release APK in GitHub's cloud runners.

## Build the APK without installing Android Studio

1. Create or sign in to a GitHub account.
2. Create a **new, private repository** (recommended).
3. Extract this ZIP on your computer.
4. Upload all files and folders from the extracted project to the repository. Make sure the `.github/workflows/android-apk.yml` file is included.
   - If GitHub's web uploader hides dot-folders, use GitHub Desktop or the `git` command line so the `.github` folder is uploaded.
5. Open the repository's **Actions** tab.
6. Select **Build Android APK**.
7. If it has not run automatically after the first push, choose **Run workflow**.
8. Wait for the workflow to finish successfully.
9. Open the completed workflow run. Under **Artifacts**, download `ertms-swipe-learning-android-apk`.
10. Extract the downloaded artifact ZIP. It contains `app-release.apk`. Transfer that APK to your Android phone and install it. Android may ask you to allow installation from that source.

## Important notes

- The workflow builds an installable **release APK**. It is not signed with a Google Play upload key; the default Flutter release build is suitable for direct testing/sideloading, not a finished Play Store publishing setup.
- The workflow generates the Android project files during the cloud build, so this starter project does not need a checked-in `android/` folder.
- The iPhone app must be built separately on macOS with Xcode. This workflow only produces Android APKs.
- The sample ERTMS cards are illustrative placeholders, not verbatim official Subset requirements. Use authorized/licensed standards content before distribution.
- GitHub Actions usage and artifact availability are subject to GitHub account limits and retention settings.

## Local build alternative

With Flutter installed:
```bash
flutter create --platforms=android --project-name ertms_swipe_learning .
flutter pub get
flutter build apk --release
```
