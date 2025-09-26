#!/bin/bash

# Simple Backup System - No SSH Transfer Required
# Creates backups on VPS that you can download via VS Code

echo "🚀 Creating WordPress backups for manual download..."
echo "⏰ Started at: $(date)"
echo ""

# Run the backup
/root/backup-all-sites.sh

if [ $? -eq 0 ]; then
    echo ""
    echo "🎉 BACKUP COMPLETED SUCCESSFULLY!"
    
    # Show available backups
    echo ""
    echo "📚 Available backups in /root/backups/:"
    ls -lh /root/backups/*.tar.gz 2>/dev/null | tail -5
    
    echo ""
    echo "📥 TO DOWNLOAD:"
    echo "1. In VS Code Explorer, navigate to /root/backups/"
    echo "2. Right-click on the .tar.gz file"
    echo "3. Select 'Download...'"
    echo "4. Save to your local machine"
    
    echo ""
    echo "💾 Latest backup: $(ls -t /root/backups/*.tar.gz | head -1 | xargs basename)"
    echo "📊 Size: $(ls -lh /root/backups/*.tar.gz | tail -1 | awk '{print $5}')"
    
    # Setup daily cron job if not exists
    if ! crontab -l 2>/dev/null | grep -q "backup-simple.sh"; then
        echo ""
        echo "⏰ Setting up daily automatic backups at 2 AM..."
        (crontab -l 2>/dev/null; echo "0 2 * * * /root/backup-simple.sh >> /root/backup-cron.log 2>&1") | crontab -
        echo "✅ Daily backups scheduled!"
    fi
    
else
    echo "❌ Backup failed. Please check the backup script."
    exit 1
fi

echo ""
echo "⏰ Completed at: $(date)"