#!/bin/bash

tweets=$1
net=$2

total=$(tail -n +2 "$tweets" | wc -l)

cut -f2 "$net" | sort | uniq -c | awk '{print $2 "\t" $1}' > user_counts.tmp

tail -n +2 "$tweets" | cut -f4 | tr -d '"' | tr "," "\n" | tr 'A-Z' 'a-z' \
  | grep -v '^$' | sort | uniq -c | awk '{print $2 "\t" $1}' > overall_counts.tmp

awk -F'\t' '
  NR==FNR { b[$1]=1; next }
  FNR==1  { next }
  ($2 in b) {
    gsub(/"/, "", $4)
    n = split($4, h, ",")
    for (i = 1; i <= n; i++)
      if (h[i] != "") print $2 "\t" tolower(h[i])
  }' user_counts.tmp "$tweets" | sort | uniq -c | awk '{print $2 "\t" $3 "\t" $1}' > user_hashtag_counts.tmp

awk -F'\t' -v OFS='\t' -v total="$total" '
  FILENAME=="user_counts.tmp"    { ucount[$1] = $2; next }
  FILENAME=="overall_counts.tmp" { ocount[$1] = $2; next }
  {
    user = $1; tag = $2; c = $3
    freq_sub = c / ucount[user]
    freq_all = ocount[tag] / total
    print tag, user, freq_sub / freq_all, freq_sub, freq_all, c, ocount[tag], ucount[user], total
  }' user_counts.tmp overall_counts.tmp user_hashtag_counts.tmp | sort -t$'\t' -k3,3nr

rm -f user_counts.tmp overall_counts.tmp user_hashtag_counts.tmp
