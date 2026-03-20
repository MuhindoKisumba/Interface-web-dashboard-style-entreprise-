#!/usr/bin/env pwsh

$db = "network.db"

function Insert-Data($ip, $hostname, $mac, $bytes) {
    $mb = [math]::Round($bytes / 1MB, 2)
    $gb = [math]::Round($bytes / 1GB, 3)
    $date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    $query = @"
INSERT INTO traffic (timestamp, ip, hostname, mac, bytes, mb, gb)
VALUES ('$date', '$ip', '$hostname', '$mac', $bytes, $mb, $gb);
"@

    sqlite3 $db $query
}

# ARP
$arpTable = @{}
arp -an | ForEach-Object {
    if ($_ -match "\((\d+\.\d+\.\d+\.\d+)\)\s+at\s+([0-9a-f:]+)") {
        $arpTable[$matches[1]] = $matches[2]
    }
}

# IPTABLES
iptables -N NET_STATS 2>/dev/null
iptables -C FORWARD -j NET_STATS 2>/dev/null || iptables -A FORWARD -j NET_STATS

$raw = iptables -L NET_STATS -v -n -x

foreach ($line in $raw) {
    if ($line -match "^\s*(\d+)\s+(\d+)\s+.*\s+(\d+\.\d+\.\d+\.\d+)") {

        $ip = $matches[3]
        $bytes = [int64]$matches[2]

        $hostname = "Unknown"
        try {
            $dns = nslookup $ip 2>$null
            if ($dns -match "name = (.+)") {
                $hostname = $matches[1]
            }
        } catch {}

        $mac = $arpTable[$ip]
        if (-not $mac) { $mac = "Unknown" }

        Insert-Data $ip $hostname $mac $bytes
    }
}
