Simple Mail Transfer Protocol (SMTP).

Obviously uses [[TCP]] we care about data.

Mail Servers form the core of the e-mail infrastructure, every recipient has a mailbox located in one of the mail servers.

SMTP Basics:
 - Lowkey ancient, converts body into 7-bit ASCII so it has to be decoded on the way back
 - What happens when Alice wants to send Bob a simple ASCII message?
	 - Alice invokes her user agent for e-mail and provides Bob's address and instructs her user agent to send the message.
	 - Alice's user agent sends the message to her mail server, where it is placed in a message queue.
	 - The client side (Alice), sees the the message in the message queue and opens up a TCP connection to Bob's SMTP server running on his mail server.
	 - After the handshake, the SMTP client sends Alice's message into the TCP connection.
	 - Once at Bob's mail server, the message is plopped into his mailbox by his mail server.
	 - Bob then can invoke his user agent to read his message at any time he pleases.
	 - SMTP does not use any intermediary servers, so if the client's server is in Alaska and the receiver is in Turkey a direct TCP connection is made.


Protocol:

