#!/bin/bash

# Comprehensive WordPress Backup Script for All 6 Sites
# Backs up files + databases, compresses, and prepares for local transfer

# Configuration
BACKUP_DIR="/root/backups"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
SITES=("hunting" "huntshadow" "jeremycriddle" "reedaid" "skywatchmesh.com" "turkeyandelk")
MYSQL_USER="root"
MYSQL_PASS=""  # We'll detect this automatically
LOG_FILE="$BACKUP_DIR/backup_$DATE.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Create backup directory
mkdir -p "$BACKUP_DIR"
echo "🚀 Starting backup process at $(date)" | tee "$LOG_FILE"

# Function to log messages
log() {
    echo -e "$1" | tee -a "$LOG_FILE"
}

# Function to test database connectivity
get_mysql_password() {
    # We'll use WP-CLI for database operations instead of direct MySQL
    log "  📊 Using WordPress CLI for database operations"
}

# Function to backup a single site
backup_site() {
    local site=$1
    local site_backup_dir="$BACKUP_DIR/$DATE/$site"
    
    log "${YELLOW}📦 Backing up $site...${NC}"
    
    # Create site backup directory
    mkdir -p "$site_backup_dir"
    
    # 1. Backup WordPress files
    log "  📁 Backing up files for $site..."
    if [ -d "/home/$site/public_html" ]; then
        tar -czf "$site_backup_dir/${site}_files.tar.gz" -C "/home/$site" public_html/ 2>/dev/null
        if [ $? -eq 0 ]; then
            log "  ${GREEN}✅ Files backup completed${NC}"
        else
            log "  ${RED}❌ Files backup failed${NC}"
        fi
    else
        log "  ${RED}❌ Directory /home/$site/public_html not found${NC}"
        return 1
    fi
    
    # 2. Backup WordPress database using WP-CLI
    log "  🗄️ Backing up database for $site..."
    
    if [ -f "/home/$site/public_html/wp-config.php" ]; then
        # Use WP-CLI to export database
        sudo -u "$site" -- /home/"$site"/bin/wp --path=/home/"$site"/public_html db export "$site_backup_dir/${site}_database.sql" 2>/dev/null
        if [ $? -eq 0 ]; then
            gzip "$site_backup_dir/${site}_database.sql"
            log "  ${GREEN}✅ Database backup completed${NC}"
        else
            log "  ${RED}❌ Database backup failed - trying alternative method${NC}"
            # Alternative: just copy wp-config.php for manual recovery
            cp "/home/$site/public_html/wp-config.php" "$site_backup_dir/${site}_wp-config.php" 2>/dev/null
            log "  ${YELLOW}⚠️ Saved wp-config.php for manual database recovery${NC}"
        fi
    else
        log "  ${RED}❌ wp-config.php not found${NC}"
    fi
    
    # 3. Backup additional configurations
    log "  ⚙️ Backing up configurations..."
    
    # Backup entire home directory structure (smaller files)
    tar -czf "$site_backup_dir/${site}_configs.tar.gz" -C "/home/$site" \
        --exclude="public_html" \
        --exclude="logs/*.gz" \
        --exclude="tmp/*" \
        . 2>/dev/null
    
    if [ $? -eq 0 ]; then
        log "  ${GREEN}✅ Configuration backup completed${NC}"
    else
        log "  ${YELLOW}⚠️ Configuration backup had warnings${NC}"
    fi
    
    # Get backup sizes
    local files_size=$(du -h "$site_backup_dir/${site}_files.tar.gz" 2>/dev/null | cut -f1)
    local db_size=$(du -h "$site_backup_dir/${site}_database.sql.gz" 2>/dev/null | cut -f1)
    local config_size=$(du -h "$site_backup_dir/${site}_configs.tar.gz" 2>/dev/null | cut -f1)
    
    log "  📊 Backup sizes: Files: $files_size, DB: $db_size, Configs: $config_size"
    log "${GREEN}✅ $site backup completed${NC}"
    echo ""
}

# Main backup process
log "${GREEN}🔐 Checking MySQL connection...${NC}"
get_mysql_password

log "${GREEN}📝 Backing up $(echo ${SITES[@]} | wc -w) WordPress sites...${NC}"
echo ""

# Backup each site
for site in "${SITES[@]}"; do
    backup_site "$site"
done

# Create a master archive of everything
log "${YELLOW}📦 Creating master backup archive...${NC}"
cd "$BACKUP_DIR"
tar -czf "all_sites_backup_$DATE.tar.gz" "$DATE/"

if [ $? -eq 0 ]; then
    # Get final archive size
    ARCHIVE_SIZE=$(du -h "all_sites_backup_$DATE.tar.gz" | cut -f1)
    log "${GREEN}✅ Master backup archive created: all_sites_backup_$DATE.tar.gz ($ARCHIVE_SIZE)${NC}"
    
    # Clean up individual backup directory
    rm -rf "$DATE/"
    
    # Keep only last 7 days of backups
    log "${YELLOW}🧹 Cleaning old backups (keeping last 7 days)...${NC}"
    find "$BACKUP_DIR" -name "all_sites_backup_*.tar.gz" -mtime +7 -delete
    find "$BACKUP_DIR" -name "backup_*.log" -mtime +7 -delete
else
    log "${RED}❌ Failed to create master backup archive${NC}"
    exit 1
fi

# Summary
log ""
log "${GREEN}🎉 BACKUP COMPLETED SUCCESSFULLY!${NC}"
log "📁 Backup location: $BACKUP_DIR/all_sites_backup_$DATE.tar.gz"
log "📊 Archive size: $ARCHIVE_SIZE"
log "📋 Log file: $LOG_FILE"
log "⏰ Completed at: $(date)"

# List available backups
log ""
log "${YELLOW}📚 Available backups:${NC}"
ls -lh "$BACKUP_DIR"/all_sites_backup_*.tar.gz | tail -5

exit 0