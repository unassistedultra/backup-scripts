# GitHub-Based Recovery Instructions for AI Assistant

## Context
I had a Debian 13 VPS with Virtualmin running 6 WordPress sites. Everything was backed up to GitHub. I need to restore from GitHub repositories only.

## My GitHub Account
- **Username**: unassistedultra
- **Email**: unassistedultra@gmail.com
- **Repositories to restore**:
  - `backup-scripts` - Backup automation system
  - `uap-intelligence-filter` - WordPress plugin for UAP content filtering
  - `wordpress-sites-config` - WordPress configurations and plugins

## My WordPress Sites (6 total)
1. hunting.diy (directory: `/home/hunting/`)
2. huntshadow.com (directory: `/home/huntshadow/`)  
3. jeremycriddle.com (directory: `/home/jeremycriddle/`)
4. reedaid.com (directory: `/home/reedaid/`)
5. skywatchmesh.com (directory: `/home/skywatchmesh.com/`)
6. turkeyandelk.com (directory: `/home/turkeyandelk/`)

---

## Step 1: GitHub Access Setup

### 1.1 Configure Git
```bash
git config --global user.name "unassistedultra"
git config --global user.email "unassistedultra@gmail.com"
git config --global init.defaultBranch main
```

### 1.2 Generate SSH Key for GitHub
```bash
ssh-keygen -t ed25519 -f ~/.ssh/github_key -N ""
cat ~/.ssh/github_key.pub
```
**Action**: Copy the output and add it to GitHub.com → Settings → SSH and GPG Keys → New SSH Key

### 1.3 Configure SSH
```bash
cat > ~/.ssh/config << 'EOF'
Host github.com
  IdentityFile ~/.ssh/github_key
  User git
EOF
```

### 1.4 Test GitHub Connection
```bash
ssh -T git@github.com
```
Should show: "Hi unassistedultra! You've successfully authenticated..."

---

## Step 2: Clone All Repositories

```bash
mkdir -p /root/recovery && cd /root/recovery

# Clone all three repositories
git clone git@github.com:unassistedultra/backup-scripts.git
git clone git@github.com:unassistedultra/uap-intelligence-filter.git  
git clone git@github.com:unassistedultra/wordpress-sites-config.git
```

---

## Step 3: Restore Backup System

```bash
# Copy backup scripts to root directory
cp backup-scripts/*.sh /root/
chmod +x /root/*.sh

# Set up backup automation (weekly backups every Sunday 2 AM)
echo "0 2 * * 0 /root/weekly-backup.sh >> /root/backup-cron.log 2>&1" >> /etc/crontab

# Set up git automation (30 min after backups)  
echo "30 2 * * 0 /root/git-auto-backup.sh" >> /etc/crontab
```

---

## Step 4: Restore WordPress Configuration

### 4.1 Install UAP Intelligence Filter
```bash
# Copy to each WordPress site that needs it (primarily skywatchmesh.com)
cp uap-intelligence-filter/uap-intelligence-filter.php /home/skywatchmesh.com/public_html/wp-content/mu-plugins/

# Set proper ownership
chown -R www-data:www-data /home/skywatchmesh.com/public_html/wp-content/mu-plugins/
```

### 4.2 Apply Site Configurations
```bash
# The wordpress-sites-config repo contains shared configurations
# Copy any custom themes, plugins, or configs as needed
# (Specific files depend on what was backed up in the repo)
```

---

## Step 5: Set Up Git Synchronization

```bash
# Create GitHub repository directories for ongoing sync
mkdir -p /root/github-repos
cp -r /root/recovery/* /root/github-repos/

# Set up remote origins for each repo
cd /root/github-repos/backup-scripts && git remote set-url origin git@github.com:unassistedultra/backup-scripts.git
cd /root/github-repos/uap-intelligence-filter && git remote set-url origin git@github.com:unassistedultra/uap-intelligence-filter.git  
cd /root/github-repos/wordpress-sites-config && git remote set-url origin git@github.com:unassistedultra/wordpress-sites-config.git
```

---

## Step 6: Test Everything

```bash
# Test backup system
/root/weekly-backup.sh

# Test git synchronization
/root/git-auto-backup.sh

# Verify cron jobs
crontab -l | grep backup
```

---

## Important Notes for AI Assistant

### Current System Details
- **OS**: Debian 13 with Virtualmin
- **Web Server**: Apache2 (via Virtualmin)
- **Database**: MySQL/MariaDB (via Virtualmin)  
- **PHP**: Latest version via Virtualmin
- **WordPress**: Version 6.8.2 across all sites

### Key File Locations
- WordPress sites: `/home/SITENAME/public_html/`
- Backup scripts: `/root/`
- GitHub repos: `/root/github-repos/`
- Cron jobs: `/etc/crontab`
- Logs: `/root/logs/`

### What Each Repository Contains

**backup-scripts**:
- `weekly-backup.sh` - Main backup script (runs weekly, keeps 4 backups)
- `git-auto-backup.sh` - Syncs changes to GitHub automatically
- `backup-rotation.sh` - Backup management (optional)
- `README.md` - Documentation

**uap-intelligence-filter**:
- `uap-intelligence-filter.php` - WordPress mu-plugin for filtering UAP content
- Designed to filter RSS feed imports for quality control
- Should be installed in skywatchmesh.com primarily

**wordpress-sites-config**:
- Shared configurations across all 6 WordPress sites
- Custom plugins, themes, and settings
- Site inventory and documentation

### Recovery Priority
1. Get backup system working first (most critical)
2. Restore UAP filter to skywatchmesh.com (main intelligence site)  
3. Apply any shared configurations to all sites
4. Set up automated synchronization to GitHub

### Success Criteria
- All 6 WordPress sites are accessible
- Weekly backups run automatically every Sunday
- UAP Intelligence Filter is active on skywatchmesh.com
- Changes automatically sync to GitHub repositories
- System is self-maintaining

---

**Last Updated**: September 26, 2025
**For AI Assistant**: These are the exact steps to restore my WordPress infrastructure from GitHub repositories only.