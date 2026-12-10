#!/bin/bash
echo "Mencoba menulis berkas 50 MB..."
head -c 50000000 /dev/zero > besar.bin || exit $?
echo "Berkas selesai ditulis"
