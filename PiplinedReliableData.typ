
#let course = "CPSC 317"
#let lecture_num = "1"
#let topic = "Pipelined Reliable Data"
#let date = datetime.today().display()

// Page setup
#set page(
  paper: "us-letter",
  margin: (x: 1in, y: 1in),
  numbering: "1",
)

#set text(
  font: "New Computer Modern",
  size: 12pt,
)

#set par(
  justify: true,
  leading: 0.65em,
)

// Heading styles
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(
  above: 1.5em,
  below: 1em,
  text(size: 16pt, weight: "bold", it.body),
)

// Theorem-like environments
#let theorem(title: none, body) = block(
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  fill: rgb("#e8f4f8"),
  stroke: rgb("#0077be") + 1pt,
)[
  #text(weight: "bold", fill: rgb("#0077be"))[
    Theorem#if title != none [ (#title)]
  ]
  #body
]

#let definition(title: none, body) = block(
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  fill: rgb("#f0f8e8"),
  stroke: rgb("#4a7c2e") + 1pt,
)[
  #text(weight: "bold", fill: rgb("#4a7c2e"))[
    Definition#if title != none [ (#title)]
  ]
  #body
]

#let example(body) = block(
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  fill: rgb("#fff8e8"),
  stroke: rgb("#d4a520") + 1pt,
)[
  #text(weight: "bold", fill: rgb("#d4a520"))[Example]
  #body
]

#let note(body) = block(
  width: 100%,
  inset: 10pt,
  radius: 4pt,
  fill: rgb("#f8f8f8"),
  stroke: rgb("#666666") + 1pt,
)[
  #text(weight: "bold")[Note: ]#body
]

// Title
#align(center)[
  #text(size: 18pt, weight: "bold")[#course]

  #text(size: 14pt)[Lecture #lecture_num: #topic]

  #text(size: 10pt, style: "italic")[#date]

  #line(length: 100%, stroke: 0.5pt)
]

#v(1em)

#let ip(..args) = $lr(angle.l #args.pos().join($,$) angle.r, size: #50%)$

#let cvec(..args) = $mat(delim: "[", align: #right, #args.pos().join($ ; $))$

// #let matright(..aa) = math.mat(delim: "(", ..aa
//   .pos()
//   .map(row => row.map(y => {
//     y
//     [$&$]
//   })))

#let matright(..aa) = math.mat(
  ..aa
    .pos()
    .map(row => row.map(y => {
      y
      v(8mm)
    })),
)

// ============================================================
// Your notes start here
// ============================================================



== Pipelined Data Transfer vs Stop-and-wait

- The previous protocol functions as it should but it has a large performance problem
  since by design it is a stop and wait protocol. We also recognize that our protocol is a an
  alternating-bit protocol due to the fact that packet sequence numbers alternate between 0 and 1.

- To know the difference between a stop-and-wait protocol and a pipelined one, consider two hosts
  one located on the West coast the other on the East. The RTT is approximately 30 milliseconds and suppose
  that they are connected by a channel with a transmision rate R of 1 Gbps ($10^9$ bits per second) and packet
  size L of 1000 bytes (8000 bits). The time actually needed to transmit one packet on out link is.

  $
    d_("trans") = L / R = frac(8000 "bits", 10^9 "bits/sec") = 8 "microseconds"
  $

  Due to our $d_("trans")$ of 8 microseconds, the packet makes a 15.008-msec ($(R T T) / 2 + L / R$)journey before the last bit is received at
  the receiver. So we can calculate the utilization of the sender and judge how well we are using our link.


  $
    U_("sender") = frac(d_("trans"), R T T + d_("trans") = 0.08 / 30.008 = 0.00027)
  $

  Our utilization means that the sender was busy only 2.7 hundreths of one percent of the time. So our sender
  was able to send only 1000 bytes in 30.008 milliseconds, a throughput of 267 kbps even though we have a 1Gbps link. Further,
  we ignored other lower-layer delays and processing as well as queueing delays, which would only make it even slower.

- Our solution to this performance problem is to switch from operating in a stop-and-wait manner and allow the sender to send multiple packets
  without waiting for acknowledgements. So for example if we transmit 3 packets before having to wait for an ACK, we can essentially
  triple the utilization of the sender. This technique is called _pipelining_. However it arises some concerns.

  +
    The range of sequence numbers must be increased, since each in-transit packet must have a unique sequence number and there may be
    multiple, in tranit, unacknowledged packets.

  +
    The sender and receiver side of the protocol may have to buffer more than one buffer. This is because, at least, the sender will have to
    buffer packets that haven't recieved their ACK. We may also need to buffer correctly recieved packets at the receiver side.

  +
    Both of these concerns will depend on the manner in which a protocol responds to lost, corrupted, and overly delayed packets. We will
    introduce Go-Back-N and selective repeat.



== Go-Back-N (GBN)

- In GBN, the sender is allowed to transmit multiple packets (when available) without waiting for acknowledgements, but is constrained
  to have a maximum number of $N$ unacknowledged packets in the pipeline.

- Now imagine, from the sender's perspective, its view of the range of sequence numbers. GBN itself can be classified as a sliding-window protocol, meaning
  that, imagine we have a range of sequence numbers, with _base_ pointing to the sequence number of the oldest unacknowledged packet. Next to it we have _nextseqnum_ the smallest
  unused sequence number, call the range between _base_ and _nextseqnum_, _N_. We can say that numbers from [0, _base_ - 1] are acknowledged and the range [_base_, _nextseqnum_] are packets that have been sent
  but not acknowledged yet. Finally, we can call the range [_nextseqnum_, _base_ - _N_ - 1] to be designated for packets that can be sent immdiately, think of this as an emergency reservation in case the top layer sends data.

- Details of GBN

  - When a a packet send is invocated from above, our sender must check if there are _N_ ourstanding, unacknowledged packets. If the window has space we create a packet and send it. If our window is full, the sender sends
    data back to the upper later.

  - In the GBN protocol an ACK for a packet with a sequence number _n_ is taken to be a cumulative acknowledgement, meaning that this packet, because of the sequence in which packets must be acknowledged, means that all
    packets with a sequence number up to and including _n_ have been correctly recieved at the received.

  - In timeouts, GBN, similar to the stop-and-wait protocol, uses a timer to recover from lost data or acknowledgement packets. If a timeout occurs, our sender will simply send all packets have been sent previously yet have not been acknowledged.
    Our sender uses a single timer, which can be thought of as a timer for the oldest transmitted but not yet acknowledged packet. So it's a timer to ensure that the sender is constantly receiving ACKs, when an ACK is received the timer is paused
    and when there are no ourstanding packets the timer is stopped.

  - The receiver's actions are simple. If a packet with a sequence number _n_ is received correctly and in order, the receiver sends back an ACK for the packet. In any other case, the receiver discards the packets and resends an ACK for the most recently
    received in-order packet. Note that since packets are delivered one at a time to the upper layer, if packet _k_ has been received and delivered then all packets with a sequence number less than _k_ have also been delivered. We also just discard packets
    arrive out of order due to the nature of our sender's retransmission, it will just send back the entire range of packets specified by the ACK sent by the receiver which specifies the last correctly received packet.



== Selective Repeat (SR)
- The bad thing about GBN is that, while it allows the sender to use potentially max out its utilization, a simple packet error can cause many packets to be retransmitted, some unnecessarily. As the probalility of channel errors increases, the pipeline
  can become filled with these unnecessary retransmissions. Selective repeat avoids unnecessary retransmissions by having the sender retransmit only rhose packets that it suspects were received in error at the receiver.
- So SR requires that the sender retransmits individual packets suspected to be received in error. This requires the receiver to individually acknowledge correctly received packets. In this protocol we will use a window size of _N_ to limit
  the amount of outstanding packets. However in this implementation, there are packets that have been acknowledged in the window. The SR receiver will acknowledge a correctly received packet regardless if it is out of order or not. Packets received out of order
  are buffered by th receiver until the missing packets (lower sequence number) are received, then the whole chunk of packets is passed to the upper-layer.

- Details for SR sender

  - Data is received from above. When the data is received, the sender checks the next available sequence number for the packet. If the sequence number is within the window _N_ then a packet is created and sent
    otherwise the packet is buffered or sent back to the upper-layer.

  - If a timeout occurs, a timer is also used to protect SR against lost packets. However, each packet must now have its own logical timer, since only a single packet will be transmitted on timeout. So now each indici
    packet has its own timer to check for timeout.


  - When an ACK is received, the SR sender marks that packet as acknowledged, provided that it is in the window. If the packets sequence number is equal to the base of the window _N_, the window base
    is moved forward to the unacknowledged packet with the smallest sequence number, meaning that a window can move forward by more than one sequence number in the case that multiple packets in the window have been acknowledged.
    Now that window moves, all the packets that were deemed to have sequence number too high for the window are transmitted.

- Details for SR receiver

  - If a packet with a sequence number within the receiver's window is correctly received, a selective ACK is returned to the sender. If the packet is a new one, it is buffered



