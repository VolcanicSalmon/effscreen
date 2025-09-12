awk '
  /^>/ {
    if (match($0, /probability: ([0-9.]+)/, a)) {
      prob = a[1]
      keep = (prob >= 0.95)
    } else {
      keep = 0
    }
    if (keep) print
    next
  }
  { if (keep) print }
' *E.fa > xano_high95.faa
