#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo
    echo "Usage:"
    echo "  bash upload_ftp_nohup.sh <input_folder> <md5_file_path> <ftp_host> <ftp_dir> <ftp_user> <ftp_password> [file_pattern]"
    echo
    echo "Example:"
    echo "  bash upload_ftp_nohup.sh \\"
    echo "    /home/jovyan/work/shared/cellranger/fastq \\"
    echo "    /home/jovyan/work/shared/cellranger/fastq/fastq_md5_for_annotare.txt \\"
    echo "    ftp-private.ebi.ac.uk \\"
    echo "    /prod/mpl4f364-1jh8x4hw87uxf \\"
    echo "    annotare \\"
    echo "    annotare1 \\"
    echo "    '*.fastq.gz'"
    echo
}

if [[ $# -lt 6 ]]; then
    usage
    exit 1
fi

INPUT_DIR="$1"
MD5_FILE="$2"
FTP_HOST="$3"
FTP_DIR="$4"
FTP_USER="$5"
FTP_PASS="$6"
FILE_PATTERN="${7:-*.fastq.gz}"

if [[ ! -d "$INPUT_DIR" ]]; then
    echo "ERROR: input folder does not exist:"
    echo "$INPUT_DIR"
    exit 1
fi

if [[ ! -f "$MD5_FILE" ]]; then
    echo "ERROR: MD5 file does not exist:"
    echo "$MD5_FILE"
    exit 1
fi

if ! command -v lftp >/dev/null 2>&1; then
    echo "ERROR: lftp is not installed."
    echo "Install it on Ubuntu/Debian with:"
    echo "  apt-get update && apt-get install -y lftp"
    echo
    echo "Install it on macOS with Homebrew:"
    echo "  brew install lftp"
    exit 1
fi

LOG_FILE="$INPUT_DIR/upload_ftp_$(date +%Y%m%d_%H%M%S).log"
MD5_BASENAME="$(basename "$MD5_FILE")"

echo "Launching FTP upload with nohup..."
echo "Input folder: $INPUT_DIR"
echo "File pattern: $FILE_PATTERN"
echo "MD5 file:     $MD5_FILE"
echo "FTP host:     $FTP_HOST"
echo "FTP dir:      $FTP_DIR"
echo "FTP user:     $FTP_USER"
echo "Log file:     $LOG_FILE"
echo

nohup bash -c "
set -euo pipefail

cd '$INPUT_DIR'

echo 'Started FTP upload: ' \$(date)
echo 'Input folder: $INPUT_DIR'
echo 'FTP destination: $FTP_HOST:$FTP_DIR'
echo

cp '$MD5_FILE' './$MD5_BASENAME'

lftp -u '$FTP_USER','$FTP_PASS' '$FTP_HOST' <<LFTP
set ftp:ssl-allow no
set net:max-retries 10
set net:timeout 60
set net:reconnect-interval-base 20
set net:reconnect-interval-max 120

cd $FTP_DIR
pwd

mput $FILE_PATTERN
put $MD5_BASENAME

bye
LFTP

echo
echo 'Finished FTP upload: ' \$(date)
" > "$LOG_FILE" 2>&1 &

PID=$!

echo "Upload job started."
echo "PID: $PID"
echo
echo "Monitor with:"
echo "  tail -f $LOG_FILE"
echo
echo "Check if still running with:"
echo "  ps -p $PID"
echo
echo "Or check lftp process with:"
echo "  ps -ef | grep lftp | grep -v grep"
