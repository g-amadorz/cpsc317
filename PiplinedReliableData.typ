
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
