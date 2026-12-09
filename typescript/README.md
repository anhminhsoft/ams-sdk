# AMSoft SDK for TypeScript

Use Node.js 22 or newer and an [AMSoft account API key].

```sh
release=https://github.com/anhminhsoft/amsoft-sdk/releases/download/v0.1.0
npm install "$release/amsoft-sdk-0.1.0.tgz"
```

```typescript
import { readFile } from "node:fs/promises";
import { AMSoft } from "amsoft-sdk";

const apiKey = process.env.AMSOFT_API_KEY;
if (!apiKey) throw new Error("Set AMSOFT_API_KEY");

const result = await new AMSoft({ apiKey }).speech.assessPronunciation({
  audio: await readFile("reading.wav"),
  referenceText: "Please read the text aloud.",
});
console.log(result.score, result.words);
```

`AMSoftError` exposes the HTTP status, API error code, and `Retry-After`
header. [API reference](https://amsoft.vn/docs#request)

[AMSoft account API key]: https://amsoft.vn/account/api-keys
