# TCP Quick Overview

**TCP (Transmission Control Protocol)** is a connection-oriented, reliable transport layer protocol that guarantees data delivery between applications.

## Key Characteristics

**Connection-Oriented**: Establishes a connection before data transfer using a three-way handshake (SYN → SYN-ACK → ACK).

**Reliable Delivery**: Guarantees all data arrives correctly through:

- Acknowledgments (ACK) for received data
- Sequence numbers to track segments
- Automatic retransmission of lost packets
- Checksums for error detection

**Ordered Delivery**: Data arrives in the exact order it was sent, even if packets take different routes.

**Flow Control**: Uses sliding window mechanism to prevent fast senders from overwhelming slow receivers.

**Congestion Control**: Adjusts transmission rate based on network conditions to prevent network overload.

## How It Works

1. **Connection Setup**: Three-way handshake establishes connection
2. **Data Transfer**: Segments are sent with sequence numbers, receiver sends ACKs
3. **Connection Teardown**: Four-way handshake (FIN → ACK → FIN → ACK) closes connection gracefully

## Trade-offs

**Advantages**: Reliable, ordered, error-checked delivery  
**Disadvantages**: Higher overhead, more latency due to acknowledgments and retransmissions

## Common Uses

Web browsing (HTTP/HTTPS), email, file transfers, SSH, databases—any application where data accuracy matters more than speed.

## Implementation
[[Finite-state machine]]


TCP Congestion Lecture:
- Retransmission based on timeout:
	- A timer is sent for the first unacknowledged segments
	- when the timer expires we retransmit
	- retransmit just one segment
- Fast retransmission:
	- Four or more ACKs with same ack number trigger a retransmission without a timeout. (Triple duplicate ACK)
- Scenarios:
	- Lost data scenarios
		- Constantly estimating RTT, never timeout in less than a second.
		- Host B does not get the data. Host A will timeout. After Host A will retransmit its data. (Relatively long timeout)
	- Lost ACK scenario:
		- Host A timeout, we don't know if data got lost or ACK got lost.
		- Host A retransmits the data to Host B, and send back an ACK, we change sequence number 
		- Host B can tell the difference between data being lost and an ACK being lost while Host A cannot.
	- Premature Timeout:
		- Host A timeouts too early, we send 20 and 8 bytes, if Host A times out Host A sends back the smaller 8 bytes, when Host B gets duplicate data it sends back an ACK of sequence number 120.
		- TCP can't tell retransmitted acts vs no-retransmitted acknowledgments
	- Cumulative ACK scenario:
		- If Host A sends a segment and sends another data but the first ACK gets lost, we can continue and still
- Congestion:
	- Timeouts
	- Multiple (4) identical ACKs (triple duplicate )
- [[TCP]]
	- Is very conservative, wants to preserve network resources.
	- First sign -- Slows down a lot
		- Cuts congestion window in half
		- Multiplicative decrease.
	- No congestion
		- Add 1 segment to congestion window.
		- additive increase
	- So constantly adding segments (additive), then when congestions hits, we dramatically cut our window in half, then as congestion eases back we increase our demand again.
	- So originally we can set our congestion window to a small number since TCP is conservative.
	- Slow Start:
		- We start congestion window of 1 segments
		- Increase by 1 each time a segment is Acknowledgments
			- Which is equivalent to doubling it each time we send a window full of data with no congestion detected.
	- Many Versions:
		- Tahoe
			- Very aggressive, set congestions window to 1
		- Reno and New Reno
			- Less aggressive
			- Cuts the window in half
		- Vegas
			- Use increasing RTT as an earlier sign of apporaching congestion
			- Slow down when RTT increase
			- Speed up when RTT decrease
		- BIC
			- Increase more rapidly when recovering from congestion
			- Binary search between window
		- Cubic
			- If its been a while since last congestion event, if things are starting to be good we cans start increasing, but we cut as soon as something bad happens. Modelled with cubic function.
