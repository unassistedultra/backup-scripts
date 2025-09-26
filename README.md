# Backup Scripts Repository

This repository contains automated backup scripts for WordPress sites hosted on VPS.

## Scripts Included

- `backup-all-sites.sh` - Complete backup of all WordPress sites with databases
- `backup-simple.sh` - VS Code integrated backup with download instructions  
- `backup-and-transfer.sh` - Combined backup and transfer script
- `BACKUP_SETUP_GUIDE.md` - Setup and usage instructions

## Features

- ✅ Full WordPress site backups (files + databases)
- ✅ Automated compression and archival
- ✅ Cron job scheduling for daily backups
- ✅ VS Code integration for easy downloads
- ✅ Comprehensive logging

## Usage

Run daily automated backups:
```bash
./backup-all-sites.sh
```

For VS Code downloads:
```bash
./backup-simple.sh
```

## Cron Schedule

Backups run automatically daily at 2:00 AM via cron job.

## Sites Backed Up

1. hunting.diy
2. huntshadow.com  
3. jeremycriddle.com
4. reedaid.com
5. skywatchmesh.com
6. turkeyandelk.com

---

**Repository:** `unassistedultra/backup-scripts`
**Author:** Jeremy Criddle (@unassistedultra)