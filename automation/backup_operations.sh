#!/bin/bash
# backup_operations.sh - Automated Disaster Recovery for VetCare
# Schedule with Cron: 0 2 * * * /var/www/vetcare/automation/backup_operations.sh

DB_USER="vet_admin"
DB_PASS="AdminPass123!"
DB_NAME="vetcare_db"
BACKUP_DIR="/var/www/vetcare/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo "Starting automated backup for VetCare Cloud..."

# 1. Create MySQL Dump
mysqldump -u$DB_USER -p$DB_PASS $DB_NAME > $BACKUP_DIR/vetcare_backup_$TIMESTAMP.sql

# 2. Compress the backup
tar -czvf $BACKUP_DIR/vetcare_backup_$TIMESTAMP.tar.gz $BACKUP_DIR/vetcare_backup_$TIMESTAMP.sql

# 3. Securely remove the raw sql file
rm $BACKUP_DIR/vetcare_backup_$TIMESTAMP.sql

# 4. Simulate Upload to AWS S3 (Using AWS CLI)
# aws s3 cp $BACKUP_DIR/vetcare_backup_$TIMESTAMP.tar.gz s3://vetcare-vault/backups/

# 5. Retention: Keep only last 14 days of backups
find $BACKUP_DIR -type f -name "*.tar.gz" -mtime +14 -delete

echo "Backup process completed successfully."
