#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo
    echo "Usage:"
    echo "  bash make_md5_nohup.sh <input_folder> [file_pattern] [output_md5_file]"
    echo
    echo "Examples:"
    echo "  bash make_md5_nohup.sh /home/jovyan/work/shared/cellranger/fastq"
    echo "  bash make_md5_nohup.sh /home/jovyan/work/shared/cellranger/fastq '*.fastq.gz'"
    echo "  bash make_md5_nohup.sh /home/jovyan/work/shared/cellranger/fastq '*.fastq.gz' fastq_md5_for_annotare.txt"
    echo
}

if [[ $# -lt 1 ]]; then
    usage
    exit 1
fi

INPUT_DIR="$1"
FILE_PATTERN="${2:-*.fastq.gz}"
OUTPUT_MD5="${3:-md5_for_upload.txt}"

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "ERROR: input folder does not exist:"
    echo "$INPUT_DIR"
    exit 1
fi

cd "$INPUT_DIR"

LOG_FILE="${OUTPUT_MD5%.txt}.log"

echo "Launching MD5 calculation with nohup..."
echo "Input folder: $INPUT_DIR"
echo "File pattern: $FILE_PATTERN"
echo "MD5 output:   $INPUT_DIR/$OUTPUT_MD5"
echo "Log file:     $INPUT_DIR/$LOG_FILE"
echo

nohup bash -c "
set -euo pipefail
cd '$INPUT_DIR'

echo 'Started MD5 calculation: ' \$(date)
echo 'Input folder: $INPUT_DIR'
echo 'File pattern: $FILE_PATTERN'
echo

md5sum $FILE_PATTERN > '$OUTPUT_MD5'

echo
echo 'Finished MD5 calculation: ' \$(date)
echo 'MD5 file: $INPUT_DIR/$OUTPUT_MD5'
echo
echo 'Preview:'
cat '$OUTPUT_MD5'
" > "$LOG_FILE" 2>&1 &

PID=$!

echo "MD5 job started."
echo "PID: $PID"
echo
echo "Monitor with:"
echo "  tail -f $INPUT_DIR/$LOG_FILE"
echo
echo "Check if still running with:"
echo "  ps -p $PID"
echo
echo "When finished, your MD5 file will be:"
echo "  $INPUT_DIR/$OUTPUT_MD5"
