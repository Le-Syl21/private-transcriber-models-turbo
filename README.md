# Private Transcriber models: large-v3-turbo

Fallback copy of Whisper models used by
[Private Transcriber](https://github.com/Le-Syl21/private-transcriber), served
by GitHub Pages for networks that block Hugging Face. The app tries Hugging
Face first and only comes here when it is out of reach.

Copie de secours de modèles Whisper de
[Private Transcriber](https://github.com/Le-Syl21/private-transcriber), servie
par GitHub Pages pour les réseaux qui bloquent Hugging Face.

| Model | Variants |
|---|---|
| whisper-large-v3-turbo | 4-bit encoder and decoder (graphics card) |

The models are spread over three repositories because a GitHub Pages site
is limited to about 1 GB:
[private-transcriber-models](https://github.com/Le-Syl21/private-transcriber-models) (tiny, base),
[private-transcriber-models-small](https://github.com/Le-Syl21/private-transcriber-models-small),
[private-transcriber-models-turbo](https://github.com/Le-Syl21/private-transcriber-models-turbo).

Files over 90 MB are split into `.partNN` pieces (GitHub refuses files over
100 MB); `manifest.json` lists every file and the app joins the pieces back
while downloading. `fetch.sh` rebuilds the copy from Hugging Face.

## Licence

The weights are OpenAI's Whisper models
([MIT](https://github.com/openai/whisper/blob/main/LICENSE)), converted to
ONNX by the [onnx-community](https://huggingface.co/onnx-community) on
Hugging Face, copied here unchanged.
