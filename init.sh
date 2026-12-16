
#!/bin/sh

if [ ! -f .env ]; then
    echo ".env tidak ditemukan, membuat dari .env.example..."
    cp .env.example .env
    echo ".env berhasil dibuat!"
else
    echo ".env sudah tersedia."
fi
