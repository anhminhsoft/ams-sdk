# AMSoft SDK

Score English WAV recordings with the [AMSoft Pronunciation Assessment API].
The SDK returns overall scores, word scores, syllables, phonemes, and timing.

Create an [AMSoft account API key] and supply it at runtime. Keep app-wide
keys in your backend. The [request examples] cover all four SDKs.

## Install version 0.1.0

```sh
release=https://github.com/anhminhsoft/amsoft-sdk/releases/download/v0.1.0
npm install "$release/amsoft-sdk-0.1.0.tgz"
python -m pip install "$release/amsoft_sdk-0.1.0-py3-none-any.whl"
```

Use Node.js 22 or newer and Python 3.11 or newer.

In Xcode, add this repository as a Swift package from version 0.1.0.
Select the `AMSoftSDK` product for your target. The minimum is iOS 15.

On Android, place `amsoft-sdk-android-0.1.0.jar` from the release in
`app/libs` and add `implementation(files("libs/amsoft-sdk-android-0.1.0.jar"))`
to Gradle. Include the Internet permission and call from a background thread.

[AMSoft Pronunciation Assessment API]: https://amsoft.vn/docs
[AMSoft account API key]: https://amsoft.vn/account/api-keys
[request examples]: https://amsoft.vn/docs#request
