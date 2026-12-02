#!/bin/bash

volumes=(Vault VaultBackup OfflineVault)

for volume in ${volumes[@]}; do
    if [ -d "/Volumes/$volume" ]; then
        info=$(df -h /Volumes/$volume 2>/dev/null | grep /Volumes/$volume\$)
        pct=$(echo "$info" | awk '{print $5}')
        used=$(echo "$info" | awk '{print $3}')
        total=$(echo "$info" | awk '{print $2}')
        printf -v $volume '%s (used %s of %s)' "$pct" "$used" "$total"
    else
        printf -v $volume '%s' "⏏"
    fi
done

echo -n "⛁ "
for volume in ${volumes[@]}; do
    printf '%s%s' "$sep" "${!volume%% (*}"
    sep=/
done
echo
echo "---"
for volume in ${volumes[@]}; do
    echo "$volume: ${!volume}"
done
