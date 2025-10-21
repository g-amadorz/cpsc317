#let course = "CPSC317"
#let lecture_num = "20"
#let topic = ""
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
//



=== Autonomous Systems and Protocols


== Autonomous Systems (AS)


== Addressing in Computer Networks
- Addresses name interface not hosts, for example if we talk about a single computer it can have multiple interfaces, so it can have multiple IP addresses.
  A router's purpose is to connect different networks together, a router can 3 interfaces, so how many networks are in the picture? One network for the router and one
  for the computer and for then for the last network or around 4 since the computer can have more than one.
- We name based on interfaces due to the fact that there can be multiple data exchanges occuring within a machine, so when we make a connection we want to connect
  to the specific process requesting that data.

== What is a network?

- We can call the network, a collection of computer's and router that are owned and administered by a single organization. When we talk about forwarding, we talk about
  networks as a single shared communication medium connected to at least 2 interfaces.

=== Tier 1 Network

- Lumen, Arelion, GTT, NTT, they do not pay anything to reach customers, can reach any network across the world.

=== Tier 2 Network
- Hurrican Electric, Sprint, Korea Telecom (T1 :))Less than Tier 1, have to pay for some of the customers, have some agreements with other Autonomous systems,

=== Tier 3 Network
- Autonomous systems that do not fit the other categories, so UBC is a tier 3 network, less points of presence, only around 3.


== How does data move?
- The purpose fo the newtwork is to route data from a source to a destination.
- What's in a name?
  - Format
  - Semantics
  - Properties
- What's in an address



== Open Shortest Path First (OSPF)
OSPF is an intra-autonomous system routing protocol for serving packets between routers in individual ASes.

== Border Gateway Protocol (BGP)
BGP is an intra-autonomous system routing protocol for routing packets across a subnet of ASes or a collection of subnets.

