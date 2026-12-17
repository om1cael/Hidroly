<h1 align="center">Hidroly</h1>
<p align="center">Hidroly is a health application that helps you track and manage your water intake.</p>

<div align="center">
  <a href="https://f-droid.org/packages/com.om1cael.hidroly/"><img alt="Get it on F-Droid" src="https://img.shields.io/f-droid/v/com.om1cael.hidroly?label=F-Droid"></a>
  <a href="https://apt.izzysoft.de/fdroid/index/apk/com.om1cael.hidroly"><img alt="Get it on IzzyOnDroid" src="https://img.shields.io/endpoint?url=https://apt.izzysoft.de/fdroid/api/v1/shield/com.om1cael.hidroly&label=IzzyOnDroid"></a>
  <a href="https://hosted.weblate.org/engage/hidroly/"><img src="https://hosted.weblate.org/widget/hidroly/svg-badge.svg" alt="Translation status"></a>
  
  <img alt="GitHub Actions Workflow Status" src="https://img.shields.io/github/actions/workflow/status/om1cael/Hidroly/d_man.yaml?label=D-Man">
  <img alt="GPL-3.0 license" src="https://img.shields.io/github/license/om1cael/hidroly">
</div>

## Table of Contents
<ul>
  <li><a href="#screenshots">Screenshots</a></li>
  <li><a href="#features">Features</a></li>
  <li><a href="#installation">Installation</a></li>
  <li><a href="#getting-started">Getting Started</a></li>
  <li><a href="#contributions">Contributions</a></li>
  <li><a href="#license">License</a></li>
</ul>

## Screenshots
| <img src="./metadata/en-US/images/phoneScreenshots/1.png" />        | <img src="./metadata/en-US/images/phoneScreenshots/2.png" />     | <img src="./metadata/en-US/images/phoneScreenshots/3.png" />        |
|----------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------|
| <img src="./metadata/en-US/images/phoneScreenshots/4.png" />      | <img src="./metadata/en-US/images/phoneScreenshots/5.png" /> | <img src="./metadata/en-US/images/phoneScreenshots/6.png" />

## Features
* 💧 **Smart Hydration Tracking**: Intelligent daily goals based on your profile.
* 📈 **Summary**: Weekly, monthly and yearly chart, total intake, average intake and streak indicators.
* 🌍 **Unit System Support**: Switch between the Metric and Imperial systems.
* ⚡ **Offline**: Fast perfomance, with the bonus of no data being sent over the Internet.
* 🔗 **Health Connect Integration**: Seamlessly sync water intake data to Android's Health Connect, sharing records securely and offline with other health apps.

## Installation
Hidroly is available on [F-Droid](https://f-droid.org/packages/com.om1cael.hidroly/), [IzzyOnDroid](https://apt.izzysoft.de/fdroid/index/apk/com.om1cael.hidroly), [GitHub](http://github.com/om1cael/Hidroly/releases/latest) and the [Google Play Store](https://play.google.com/store/apps/details?id=com.om1cael.hidroly).

## Getting Started
The project pins its Flutter SDK in [.fvmrc](.fvmrc). Install [FVM](https://fvm.app/) and the Android SDK, then check out the repository:

```
# Clone the repository
git clone https://github.com/om1cael/hidroly.git
cd hidroly

# Install and use the Flutter SDK configured in .fvmrc
fvm install
fvm flutter --version
fvm flutter doctor
fvm flutter pub get

# Generate code (Drift, Freezed, and Riverpod)
fvm dart run build_runner build --delete-conflicting-outputs

# Check the project and run its tests
fvm flutter analyze
fvm flutter test

# Run the app
fvm flutter run
```

For the codebase overview and contribution workflow, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Contributions
Code, translations, bug reports, or feedback are very welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

We currently use [Weblate](https://hosted.weblate.org/projects/hidroly/) for translations.

## License
This project is licensed under [GPL-3.0](LICENSE).
