# biostudies_upload

Reusable shell scripts for preparing and uploading FASTQ files to BioStudies / Annotare FTP from a Linux server.

## Scripts

### make_md5_nohup.sh

Calculates MD5 checksums for FASTQ files in a folder and runs the job with nohup.

Example:

    bash make_md5_nohup.sh /path/to/your/folder/fastq '*.fastq.gz' fastq_md5_for_annotare.txt

Monitor:

    tail -f /path/to/your/folder/fastq_md5_for_annotare.log

When finished, the MD5 file can be pasted into Annotare.

### upload_ftp_nohup.sh

Uploads FASTQ files and the MD5 file to Annotare FTP using lftp and nohup.

Example:

    bash upload_ftp_nohup.sh \
      /path/to/your/folder/fastq \
      /path/to/your/folder/fastq/fastq_md5_for_annotare.txt \
      ftp-private.ebi.ac.uk \
      /prod/YOUR_ANNOTARE_FOLDER \
      annotare \
      annotare1 \
      '*.fastq.gz'

Monitor:

    tail -f /path/to/your/folder/fastq/upload_ftp_*.log

## Requirements

The upload script requires lftp.

On Ubuntu/Debian:

    apt-get update
    apt-get install -y lftp

On macOS:

    brew install lftp

## Important notes

The FTP folder is provided by Annotare. It usually looks like:

    /prod/mpl4f364-1jh8x4hw87uxf

Use the exact path copied from Annotare. Be careful with similar characters such as lowercase l and number 1.
