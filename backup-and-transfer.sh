#!/bin/bash

# Complete Backup & Transfer Solution
# This script backs up all 6 WordPress sites and transfers them to your local machine

echo "🚀 Starting complete backup and transfer process..."
echo "⏰ Started at: $(date)"
echo ""

# Step 1: Run the backup
echo "📦 STEP 1: Creating backups..."
/root/backup-all-sites.sh

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Backup completed successfully!"
    echo ""
    
    # Step 2: Transfer to local machine
    echo "📤 STEP 2: Transferring to local machine..."
    /root/transfer-backup.sh
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "🎉 COMPLETE SUCCESS: Backup created and transferred to local machine!"
        echo "Your WordPress sites are now safely backed up locally."
    else
        echo ""
        echo "⚠️ Backup created but transfer failed. Check transfer script configuration."
        echo "Backup is available on VPS at: /root/backups/"
    fi
else
    echo "❌ Backup failed. Please check the backup script."
    exit 1
fi

echo ""
echo "⏰ Completed at: $(date)"