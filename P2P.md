P2P architecture there is minimal or no reliance on always-on infrastructure servers. Instead, pairs of intermittently connected hosts, called peers communicate with each other.


Client-Server vs P2P for File Distribution:
- Suppose that we have a server distributing a file to *N* peers.
- The distribution time is the time it takes to get a copy of the file to all N Peers. 
- Client-Server:
	- The server must transmit one copy of the file to each of the *N* peers, so the server must transmit *NF* bits and the time it will take to distribute the file will be *NF/u_s* 
	- The the time to download *F/d_min*, so the distribution time will be max{*NF/u_s, F/d_min*}
- [[P2P]]
	- At the beginning of distribution, only the server has the file. To share this file into the community of peers, the server must send each bit at least once into its access link.


Bit-Torrent:
- All *N* + *M* machines participate as sinks of data
- The *N* hosts are called *seeds*
- All hosts are called called *peers*
- As soon as one of the *M* peers has the file they can begin to share it with other peers
- Will come back to this

E.g. --- Assume that every peer has a 1Gbps network connection. Suppose there is a (seed) peer with a 1Gigabyte file. Suppose that 1000 peers want a copy of this file, how long will it take the seed to deliver the file to all 1000 peers?

Answer --- So the seed will begin by sending unique 1/1000 portions of the file to each peer. This will take $2^(30) * 8 / 10^9 = 8.6s$. Each peer now share its block with the other 1000 peers, this takes another $8.6s$ which means the total time should be $17.2s$.

What if it is 1,000,000 clients?
- the single server case will take 1000 times longer
- The P2P case will take about the same amount of time maybe it might take three rounds rather than two.

Bit-Torent again:
- The file is broken into many pieces of fixed size, except the last one
- Protected by a cryptographic hash
- A summary (torrent file) gives the necessary start up information
	- How many pieces
	- the hash of each pieces
	- Somewhere to start looking for peers
- Policies:
	- A peers asks for the rarest piece of the file, this helps to improve the overall health of a file
	- Tit for tat
