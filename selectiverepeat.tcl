set ns [new Simulator]
$ns color 1 Blue
$ns color 2 Red

set nf [open sr.nam w]
$ns namtrace-all $nf
set tf [open sr.tr w]
$ns trace-all $tf

proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam sr.nam &
    exit 0
}

for {set i 0} {$i < 6} {incr i} {
    set n($i) [$ns node]
}

$ns duplex-link $n(0) $n(2) 2Mb 10ms DropTail
$ns duplex-link $n(1) $n(2) 2Mb 10ms DropTail
$ns duplex-link $n(2) $n(3) 1Mb 20ms DropTail
$ns duplex-link $n(3) $n(4) 2Mb 10ms DropTail
$ns duplex-link $n(3) $n(5) 2Mb 10ms DropTail
$ns queue-limit $n(2) $n(3) 10

$ns duplex-link-op $n(0) $n(2) orient right-down
$ns duplex-link-op $n(1) $n(2) orient right-up
$ns duplex-link-op $n(2) $n(3) orient right
$ns duplex-link-op $n(3) $n(4) orient right-up
$ns duplex-link-op $n(3) $n(5) orient right-down

# Packet loss on the n2-n3 link
set lossm [new ErrorModel]
$lossm set rate_ 0.03
$lossm unit pkt
$lossm ranvar [new RandomVariable/Uniform]
$lossm drop-target [new Agent/Null]
$ns lossmodel $lossm $n(2) $n(3)

# Flow 1: n0 -> n4 (Sack = Selective Repeat behaviour)
set tcp0 [new Agent/TCP/Sack1]
$tcp0 set window_ 8
$tcp0 set packetSize_ 1000
$tcp0 set class_ 1
set sink0 [new Agent/TCPSink/Sack1]
$ns attach-agent $n(0) $tcp0
$ns attach-agent $n(4) $sink0
$ns connect $tcp0 $sink0
set ftp0 [new Application/FTP]
$ftp0 attach-agent $tcp0

# Flow 2: n1 -> n5
set tcp1 [new Agent/TCP/Sack1]
$tcp1 set window_ 8
$tcp1 set packetSize_ 1000
$tcp1 set class_ 2
set sink1 [new Agent/TCPSink/Sack1]
$ns attach-agent $n(1) $tcp1
$ns attach-agent $n(5) $sink1
$ns connect $tcp1 $sink1
set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1

$ns at 0.1 "$ftp0 start"
$ns at 0.3 "$ftp1 start"
$ns at 4.5 "$ftp0 stop"
$ns at 4.5 "$ftp1 stop"
$ns at 5.0 "finish"
$ns run
