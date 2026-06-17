#!/bin/bash
# Monitor the serverless-patterns folder for changes every minute.
# If changes are detected, commit and push to GitHub.
# After 2 consecutive checks with no changes, auto-update a comment and push.

REPO_DIR="/home/kiro/workshop/sample-travel-assistant-workshop/serverless-patterns"
NO_CHANGE_COUNT=0
CHECK_INTERVAL=60  # seconds

cd "$REPO_DIR" || exit 1

while true; do
    # Check for any uncommitted changes (modified, added, deleted files)
    if [ -n "$(git status --porcelain)" ]; then
        echo "[$(date)] Changes detected. Committing and pushing..."
        git add -A
        git commit -m "Auto-commit: local changes detected at $(date '+%Y-%m-%d %H:%M:%S')"
        git push origin main 2>&1
        NO_CHANGE_COUNT=0
        echo "[$(date)] Push complete."
    else
        NO_CHANGE_COUNT=$((NO_CHANGE_COUNT + 1))
        echo "[$(date)] No changes detected. Count: $NO_CHANGE_COUNT"

        if [ "$NO_CHANGE_COUNT" -ge 2 ]; then
            echo "[$(date)] 2 consecutive checks with no updates. Adding auto-comment..."
            # Update a comment in the README
            TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
            echo "<!-- Auto-update check: $TIMESTAMP -->" >> "$REPO_DIR/README.md"
            git add -A
            git commit -m "Auto-update: added timestamp comment at $TIMESTAMP"
            git push origin main 2>&1
            NO_CHANGE_COUNT=0
            echo "[$(date)] Auto-comment pushed."
        fi
    fi

    sleep $CHECK_INTERVAL
done
