# AMS SDK for Python

Use Python 3.11 or newer and an [AMSoft account API key].

```sh
python -m pip install amsoft-sdk
```

```python
import os
from pathlib import Path
from amsoft_sdk import AMS

ams = AMS(api_key=os.environ["AMSOFT_API_KEY"])
result = ams.speech.assess_pronunciation(
    audio=Path("reading.wav"),
    reference_text="Please read the text aloud.",
)
print(result["score"], result["words"])
```

`AMSError` exposes the HTTP status, API error code, and `Retry-After`
header. [API reference](https://amsoft.vn/docs#request)

[AMSoft account API key]: https://amsoft.vn/account/api-keys
