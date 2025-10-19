**Reliable Channel:**
		*Sending:*
			The sending side of rdt accepts data from the upper layer, it turns it into a packet, the using udt_send it sends the packet into the channel.
		*Receiving:*
			The receiving side of the rdt, get a packet, extracts the data from the packet and passes the data up to the upper layer (Application?).
		Summary: This is basically useless, since errors always happen.
**Bit Error Channel:**
	- Asses how you would handle a shaky phone call, you would have to confirm that you are able to hear the other person and vice-versa. You would have to acknowledge that you heard them or that you were unable to hear them and ask for them to repeat their message. We will use this idea to implement our protocol.
	- We need three things for our protocol: 
		1. Error detection -- we need to to detect when an error has occurred, we can do this with a checksum field in our header.
		2. Receiver feedback -- we need to have a system for expressing positive or negative feedback. We can do this using NAK (negative) and ACK (positive), these only need to be a bit long.
		3. Retransmission -- a packet that is received with an error must be retransmitted
	- *Sending*: 
		- Our newest protocol has two states for the sending side of the protocol. A sender is either idle, waiting for a call from above, or waiting for an ACK or NAK. When a sender is idle, it can only send data and move to waiting state. When the sender is waiting, it can either receive an ACK or NAK, if the latter, the sender retransmits the data and waits again. If the former, the protocol just moves back to idle.
	- *Receiving*:
		- Our receiving side of the protocol is essentially the same as the reliable channel, except it can send either an ACK back to the sender or a NAK.
	- *Summary*:
		- We basically have implemented a decent protocol for error handling however, the question arises as to what happens if our ACK or NAK is corrupted.

**Bit Error Channel (better)**
	- The new issue is we can't know if the data was sent or received if our ACK or NAK was corrupted :(
	- Consider three possibilities for handling corrupted ACKs or NAKs.
		1. Basically cat and mouse game where sender keeps asks "What did you say?" but if that's corrupted its bad news.
		2. A second alternative is to add enough checksum bits to allow the sender to detect but also to recover from bit-errors.
		3. The final approach is to just send the data again, but that introduces duplicate packets. The problem now is the receiver doesn't know if an arriving packet is a new one or a retransmission.
	- We will adopt this solution, we will add a new field to the packet and have the sender number its packets by putting a sequence number into this field. The receiver then only needs to check this sequence number to determine if the packet is new or a retransmission.
	- The new states are too annoying to describe so ill just put a picture
	- *Sending:*
		- ![[Screenshot 2025-09-30 at 18.54.42.png]]
	- *Receiving:*
		- ![[Screenshot 2025-09-30 at 18.55.34.png]]

**Lossy Channel with Bit Errors:**
	- Well now to add to the list of our problems, what if a packet is lost? Two additional concerns arise, how do we know if a packet was lost and what do we do when it is?
	- What do we do about packet loss? 
		- We can just use the same techniques we used for handling corrupted data, using retransmission and ACK etc.
	- How do we detect packet loss? 
		- We will have the sender deal with this problem. Suppose our sender's packet or it's ACK is lost, in either case no reply is forthcoming at the sender. If our sender is willing to wait long enough it can just send it again. However this raises another question, how long should the sender wait to be certain something was lost? 
		- Well we want to wait the worst-case maximum delay we think it will take a packet to propagate, process (all that jazz), but this is difficult to estimate and also we don't want to wait that long, we want to recover ASAP.
		- Our best approach is for the sender to choose a time value such that packet loss is likely, although not guaranteed so there's a chance we send duplicate data, but we have workarounds.
		- Again im too lazy to explain the different states so here are some pictures
		- *Sending:*
			- ![[Screenshot 2025-09-30 at 19.13.28.png]]
		- *Receiving:* 
			- The same just go up to the bit-error channel.

*How Do we Determine Timeout?*
- There's basically a formula for this, but first we must estimate the RTT of $t$
- $$ ERTT_i = (1- \alpha) + ERTT_{i-1} + \alpha *t $$
- So basically $ERRT_i$ is just some calculation using the previous $ERRT$ and we will use the estimate to approximate the timeout. 
- However we must also account for the deviation of $RTT$ by capturing jitter, we can do so as follows
- $$\Delta RTT_{i} = (1 - \beta ) * RTT_{i-1} + \beta * |t - ERTT_{i-1}| $$
- We choose $\alpha = 0.125$ and $\beta = 0.25$ and now we can actually calculate timeout.
- $$ERTT_{i} + 4 * \Delta RTT_{i}$$


*Pipelined Reliable Data Transfer Protocols:*
- The previous protocol, although correct, is super slow due to the fact it is a stop-and-wait protocol. We send a packet and we have wait for the ACK / NAK to send a new packet. We call these alternating-bit protocols
- 





