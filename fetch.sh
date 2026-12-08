#!/bin/sh
# Mirrors the Whisper ONNX files Private Transcriber needs from Hugging Face.
# Usage: ./fetch.sh tiny:cpu,gpu base:cpu,gpu Xenova/opus-mt-en-fr:mt
#   (a bare name means onnx-community/whisper-NAME; variants: cpu, gpu, gpuq4, mt)
#   cpu   = 8-bit encoder and decoder (WebAssembly)
#   gpu   = fp32 encoder, 4-bit decoder (WebGPU)
#   gpuq4 = 4-bit encoder and decoder (WebGPU, large models)
#   mt    = 8-bit encoder and decoder of a translation model (opus-mt)
# Files over 90 MB are split (GitHub refuses files over 100 MB);
# manifest.json lists every file with its size and parts.
set -e
cd "$(dirname "$0")"
JSON="config.json generation_config.json preprocessor_config.json tokenizer.json tokenizer_config.json"
MTJSON="config.json generation_config.json tokenizer.json tokenizer_config.json"
get() { # repo file
	mkdir -p "$1/$(dirname "$2")"
	[ -f "$1/$2" ] || [ -f "$1/$2.part00" ] ||
		curl -sfL --retry 3 -o "$1/$2" "https://huggingface.co/$1/resolve/main/$2"
}
for spec in "$@"; do
	m=${spec%%:*}
	case $m in */*) ;; *) m=onnx-community/whisper-$m ;; esac
	case ${spec#*:} in mt) for f in $MTJSON; do get "$m" "$f"; done ;; *) for f in $JSON; do get "$m" "$f"; done ;; esac
	for v in $(echo "${spec#*:}" | tr ',' ' '); do
		case $v in
		cpu) get "$m" onnx/encoder_model_quantized.onnx; get "$m" onnx/decoder_model_merged_quantized.onnx ;;
		gpu) get "$m" onnx/encoder_model.onnx; get "$m" onnx/decoder_model_merged_q4.onnx ;;
		gpuq4) get "$m" onnx/encoder_model_q4.onnx; get "$m" onnx/decoder_model_merged_q4.onnx ;;
		mt) get "$m" onnx/encoder_model_quantized.onnx; get "$m" onnx/decoder_model_merged_quantized.onnx ;;
		esac
	done
done
find onnx-community Xenova -type f 2>/dev/null -size +90M ! -name '*.part[0-9][0-9]' | while read -r f; do
	split -b 90M -d -a 2 "$f" "$f.part"
	rm "$f"
done
python3 - <<'PY'
import json, os, re, collections
files = {}
parts = collections.defaultdict(list)
for top in ('onnx-community', 'Xenova'):
  for root, _, names in os.walk(top):
    for n in sorted(names):
          p = os.path.join(root, n)
          if re.search(r'\.part\d\d$', n):
              parts[p[:-len('.part00')]].append(n)
          else:
              files[p] = {'size': os.path.getsize(p)}
for k, v in parts.items():
    files[k] = {'size': sum(os.path.getsize(os.path.join(os.path.dirname(k), x)) for x in v), 'parts': v}
json.dump({'files': dict(sorted(files.items()))}, open('manifest.json', 'w'), indent=1)
print(len(files), 'files')
PY
du -sh onnx-community Xenova 2>/dev/null || true
