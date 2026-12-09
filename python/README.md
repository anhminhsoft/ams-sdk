# AMSoft SDK for Python

Use Python 3.11 or newer and an [AMSoft account API key].

```sh
release=https://github.com/anhminhsoft/amsoft-sdk/releases/download/v0.1.0
python -m pip install \
  "$release/amsoft_sdk-0.1.0-py3-none-any.whl"
```

```python
import os
from pathlib import Path
from amsoft_sdk import AMSoft

amsoft = AMSoft(api_key=os.environ["AMSOFT_API_KEY"])
result = amsoft.speech.assess_pronunciation(
    audio=Path("reading.wav"),
    reference_text="Please read the text aloud.",
)
print(result["score"], result["words"])
```

`AMSoftError` exposes the HTTP status, API error code, and `Retry-After`
header. [API reference](https://amsoft.vn/docs#request)

[AMSoft account API key]: https://amsoft.vn/account/api-keys
