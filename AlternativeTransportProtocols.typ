#let course = "CPSC317"
#let lecture_num = "19"
#let topic = "Alternative Transport Protocols"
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

== Some other Transport Protocols
- DCCP (Datagram Congestion Control Protocol) --- No reliable delivery however does provide congestion control.
  Good for things such as multimedia straming such as online gaming.

- SCTP (Stream Control Transmission Protocol) --- Message-based like UDP, provides multiplexed application streams as well as independent
  in-order delivery. It provides reliable delivery and congestion control. So a TCP connection for each stream.

== Today's Internet

- Majority of of traffic: HTTP + TLS + TCP

- Lot of traffic suufering from inefffiecient protocols: TCP, HTTP, interaction between HTTP and TCP.


== Problems with TCP

- Expensive 3-way handshake
  - Worse with added TLS handshake for HTTPS

- RTT estimation too inefffiecient, time between transmitting a sgement and receivng ACK, sequence
  numbers confalte rodering and reliable delivery. Retransmitted segments have the same sequence number as the
  original. Confounds RTT estimates due to packet loss.


== HTTP 1.1.

- Persistent connections
- Pipelining
- Chunked encoding in ASCII (Overhead) --- So good for the reader but inefffiecient

- Limitations:
  - Small request blocked behind a large request
  - Loss of any packet prevents all transfer

  - If you request ten objects, if you lose one, you cant recieve any of them because we are waiting for the last one.
    called head-of-line blocking. If you are requesting ten independent objects, you lose one, you could still display the other 9,
    but because of the blocking you can't display any of them.



== HTTP 2.0

- Headers are encoded in binary and compressed rather than ASCII. Compressed binary format called QPACK, but it's unreadable. We have to unpack the binary to see them.

- Server allowed to push objects without being asked
  - Via "push promises" --- reduce latency for objects client likely to request, only choose to do this if it's sure it's right.
  - Client can push back and say I have it or I don't want it.
- Responses may be reordered w.r.t requests
  - Limitation: can still prevent transfers if TCP loses packets

== Improvements

- Allow non-blocking (avoid HOL blocking)
- Improve connection handshake protocol
- Reduce congestion control inefficiencies

- Do we change the TCP protocol? Where do we implement the changes? We can't necessarily apply the changes to the transport layer or in the application layer.
  Design a new solution by combining existing protocols.

== Alternative QUIC Protocols
- Quick UDP Internet Connections
- Developed by Google
- Version 1: RFC 9000

- HTTP/2 over QUIC: AKA HTTP/3
- Uses UDP more of like a library on to top of UDP.
- implemented in user space rather than in the kernel

- Integrates TLS into the transport
- Complete both TCP and TLS handshake in one RTT

== QUIC handshake

- Opportunistic handshake, we assume how you are goung to respond, first time talking to a client, we send a bunch of encrypted keys. We most likely get rejected
  but we recieve a response and we know what the client is missing from the server. Two round trips if we have never talked to the server before, and one round trip if we have talked to them

== QUIC Key Features
- Multiple streams with a single connection, lightweight create new stream if needed.
- independent streams, if one stream fails, the other streams are unaffected
- Avoids HOL blocking
- Priorities can be set

- Seperate sequence numbers for data and frame delivery --- QUIC separates the sequence numbers used for order and for RTT estimation.
- Better RTT estimation
- Mobility --- Can migrate QUIC connections from one device to another, the client selected connection ID is the key. You can migrate connection from your laptop to your phone
  you can just move the connection ID to the somewhere else without restarting.
  This ability to migrate not available in TCP.

== Packet Numbers
- Used for RTT estimation and congestion control
- Every packet gets a new one (including Retransmitted packets)
- Starts at 0
- Why is it OK to start at 0 all the time? Because packet number is encrypted, we only use an encryption key once, so no evil data can show up (obselete or malicious).

== Stream Offsets
- Used for reliable delivery
- Like the TCP sequence number
- Starts at 0


