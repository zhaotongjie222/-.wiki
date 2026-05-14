set terminal png tiny size 800,800
set output "/gorilla/home/tozh3226/wiki/Pacbio/E745_vs_ref.png"
set xtics rotate ( \
 "NZ_CP014529.1" 1.0, \
 "NZ_CP014530.1" 2765010.0, \
 "NZ_CP014531.1" 2988697.0, \
 "NZ_CP014532.1" 3021119.0, \
 "NZ_CP014533.1" 3030428.0, \
 "NZ_CP014534.1" 3047681.0, \
 "NZ_CP014535.1" 3102847.0, \
 "" 3168410 \
)
set ytics ( \
 "tig00000001" 1.0, \
 "tig00000002" 2775940.0, \
 "tig00000003" 2994499.0, \
 "tig00000004" 3025063.0, \
 "tig00000005" 3039628.0, \
 "tig00000006" 3079640.0, \
 "tig00000007" 3094858.0, \
 "tig00000008" 3120183.0, \
 "tig00000010" 3136148.0, \
 "tig00000011" 3143644.0, \
 "tig00000012" 3154596.0, \
 "tig00000013" 3170047.0, \
 "" 3177098 \
)
set size 1,1
set grid
unset key
set border 0
set tics scale 0
set xlabel "REF"
set ylabel "QRY"
set format "%.0f"
set mouse format "%.0f"
set mouse mouseformat "[%.0f, %.0f]"
set xrange [1:3168410]
set yrange [1:3177098]
set style line 1  lt 1 lw 3 pt 6 ps 1
set style line 2  lt 3 lw 3 pt 6 ps 1
set style line 3  lt 2 lw 3 pt 6 ps 1
plot \
 "/gorilla/home/tozh3226/wiki/Pacbio/E745_vs_ref.fplot" title "FWD" w lp ls 1, \
 "/gorilla/home/tozh3226/wiki/Pacbio/E745_vs_ref.rplot" title "REV" w lp ls 2
