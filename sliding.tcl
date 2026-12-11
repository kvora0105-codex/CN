# ============================================================
#  Experiment No - 6
#  Sliding Window Protocol (Go-Back-N) - Enhanced Variation
#
#  Topology:
#    [Sender1] \               / [Receiver]
#               --> [Router] --
#    [Sender2] /
#
#  Flow 1 (Blue) : Sender1 --> Receiver  Window Size = 4
#  Flow 2 (Red)  : Sender2 --> Receiver  Window Size = 8
#
#  Difference from basic code:
#  - 4 nodes instead of 2
#  - Two competing TCP flows with different window sizes
#  - Bottleneck link at Router
#  - Queue monitoring
#  - Both NAM and trace file (.tr)
# ============================================================

set ns [new Simulator]

# ----- Colors for each flow -----
$ns color 1 Blue
$ns color 2 Red

# ----- Trace Files -----
set nf [open out.nam w]
set tf [open out.tr  w]
$ns namtrace-all $nf
$ns trace-all    $tf

# ----- Finish Procedure -----
proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam out.nam &
    exit 0
}

# ============================================================
# NODES
# ============================================================
set sender1  [$ns node]   ;# Node 0 - Sender 1 (Window=4)
set sender2  [$ns node]   ;# Node 1 - Sender 2 (Window=8)
set router   [$ns node]   ;# Node 2 - Router (Bottleneck)
set receiver [$ns node]   ;# Node 3 - Receiver

# ============================================================
# LINKS
# ============================================================
# Sender links to router - higher bandwidth
$ns duplex-link $sender1 $router  2Mb 10ms DropTail
$ns duplex-link $sender2 $router  2Mb 10ms DropTail

# Router to Receiver - lower bandwidth (bottleneck)
$ns duplex-link $router $receiver 1Mb 20ms DropTail

# ----- NAM Layout -----
$ns duplex-link-op $sender1 $router  orient right-down
$ns duplex-link-op $sender2 $router  orient right-up
$ns duplex-link-op $router $receiver orient right

# ----- Monitor the bottleneck queue -----
$ns duplex-link-op $router $receiver queuePos 0.5

# ============================================================
# FLOW 1 : Sender1 -> Receiver  (Blue, Window = 4)
# Simulates Go-Back-N with small window
# ============================================================
set tcp1 [new Agent/TCP]
$tcp1 set class_      1
$tcp1 set window_     4         ;# GBN window size = 4
$tcp1 set packetSize_ 512       ;# 512 byte packets
$ns attach-agent $sender1 $tcp1

set sink1 [new Agent/TCPSink]
$ns attach-agent $receiver $sink1
$ns connect $tcp1 $sink1

set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1
$ftp1 set maxpkts_ 20           ;# Send 20 packets total

# ============================================================
# FLOW 2 : Sender2 -> Receiver  (Red, Window = 8)
# Simulates Go-Back-N with larger window
# ============================================================
set tcp2 [new Agent/TCP]
$tcp2 set class_      2
$tcp2 set window_     8         ;# GBN window size = 8
$tcp2 set packetSize_ 512       ;# 512 byte packets
$ns attach-agent $sender2 $tcp2

set sink2 [new Agent/TCPSink]
$ns attach-agent $receiver $sink2
$ns connect $tcp2 $sink2

set ftp2 [new Application/FTP]
$ftp2 attach-agent $tcp2
$ftp2 set maxpkts_ 20           ;# Send 20 packets total

# ============================================================
# SCHEDULE EVENTS
# ============================================================
# Flow 1 starts first
$ns at 0.5  "$ftp1 start"

# Flow 2 starts slightly later (staggered to show competition)
$ns at 1.0  "$ftp2 start"

# Stop flows
$ns at 7.0  "$ftp1 stop"
$ns at 8.0  "$ftp2 stop"

# End simulation
$ns at 10.0 "finish"

# ============================================================
# RUN
# ============================================================
$ns run
