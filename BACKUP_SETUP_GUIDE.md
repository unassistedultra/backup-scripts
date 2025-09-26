# Complete WordPress Backup System Setup Instructions

## 🎯 OVERVIEW
Your VPS now has a complete backup system that will:
- ✅ Backup all 6 WordPress sites (files + databases + configs)  
- ✅ Compress everything into a single archive (~610MB)
- ✅ Transfer automatically to your local machine
- ✅ Keep 7 days of backups on VPS, 14 days locally
- ✅ Run automatically every day at 2 AM

## 📋 SETUP STEPS (DO THIS ONCE)

### Step 1: Configure Your Local Machine Details
Edit the transfer script with your local machine info:
```bash
nano /root/transfer-backup.sh
```

Update these lines:
```bash
LOCAL_USER="your_username"           # Your local username
LOCAL_HOST="192.168.1.100"          # Your local machine IP
LOCAL_BACKUP_DIR="/home/your_username/vps_backups"
```

### Step 2: Generate SSH Key and Setup Access
Run the transfer script once to generate SSH keys:
```bash
/root/transfer-backup.sh
```

This will create SSH keys and show you a public key to copy.

### Step 3: Add Public Key to Your Local Machine
On your LOCAL machine, run:
```bash
mkdir -p ~/.ssh
# Copy the public key shown and paste it here:
echo 'ssh-rsa AAAAB3NzaC1yc2E...' >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

### Step 4: Test the Complete System
```bash
/root/backup-and-transfer.sh
```

This should:
1. Create backups of all 6 sites
2. Transfer them to your local machine
3. Show success messages

### Step 5: Setup Daily Automation
Add to root crontab:
```bash
crontab -e
```

Add this line:
```bash
0 2 * * * /root/backup-and-transfer.sh >> /root/backup-cron.log 2>&1
```

## 🎉 WHAT YOU GET

### Backup Contents (per site):
- ✅ **WordPress files**: Complete public_html directory
- ✅ **Database**: Full WordPress database export  
- ✅ **Configurations**: Mail, logs, SSL certs, server configs
- ✅ **wp-config.php**: Database credentials for manual recovery

### Backup Locations:
- **VPS**: `/root/backups/all_sites_backup_YYYY-MM-DD_HH-MM-SS.tar.gz`
- **Local**: `~/vps_backups/all_sites_backup_YYYY-MM-DD_HH-MM-SS.tar.gz`

### Backup Schedule:
- **Daily**: 2:00 AM server time
- **Retention**: 7 days on VPS, 14 days locally
- **Size**: ~610MB compressed

## 🔧 MANUAL COMMANDS

### Create backup now:
```bash
/root/backup-all-sites.sh
```

### Transfer latest backup:  
```bash
/root/transfer-backup.sh
```

### Do both:
```bash
/root/backup-and-transfer.sh
```

### List backups:
```bash
ls -lh /root/backups/
```

## 🚨 DISASTER RECOVERY

If you lose everything, you can restore from local backups:

1. **Transfer backup to new VPS**:
   ```bash
   scp all_sites_backup_*.tar.gz root@new-server:/root/
   ```

2. **Extract on new server**:
   ```bash
   cd /root
   tar -xzf all_sites_backup_*.tar.gz
   ```

3. **Restore each site**:
   ```bash
   # Extract site files
   cd /home/sitename  
   tar -xzf /root/DATE/sitename/sitename_files.tar.gz
   
   # Restore database (if available)
   gunzip /root/DATE/sitename/sitename_database.sql.gz
   mysql -u dbuser -p dbname < /root/DATE/sitename/sitename_database.sql
   ```

## 📊 MONITORING

### Check backup status:
```bash
tail -f /root/backup-cron.log
```

### Verify local backups:
```bash
ssh your_user@your_local_ip "ls -lh ~/vps_backups/"
```

Your WordPress sites are now bulletproof! 🛡️