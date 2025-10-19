DNS Message -- Either query or response

Packet Structure
    Question -- question for name server
    Answer -- Answers to the question (response)
    Authority
    Additional

DNS Headers
    ID -- 16 bit Id always 1337, used by the requester to match replies to outstanding queries
    QR -- 1 bit, query or respond

Types of DNS Servers:
1. Root --- More than 1000 root server instances, copies of 13 different root servers, root name servers provide the IP addresses of the TLD servers.
2. Top-level domain (TLD) --- Top-level domains such as com, org, edu, net, as well as all the country names too, us, uk, jp, etc. TLD servers provide IP addresses for authoritative servers.
3. Authoritative --- Every organization with publicly accessible hosts on the internet must provide publicly accessible DNS records that map the names of those hosts to IP addresses.
4. Local (not part of hierarchy) --- A local DNS server is not part of the hierarchy but is very important. Each ISP also has a local DNS server. When a host connects to an ISP, the ISP provides the host with the IP addresses of one or more of its local DNS servers (typically through DHCP). A host's local DNS server is typically close to the host. When a host makes a DNS query, the query is sent to the local DNS server, which acts a proxy, forwarding the query to DNS server hierarchy.

So in short, our host, does no talking with the server hierarchy, but instead at the start of our host's query, it forwards it to its ISP local DNS server, where that server actually acts as the host as in it does the talking with the server hierarchy.

![[Screenshot 2025-10-09 at 08.49.27.png]]

DNS Resolution Process:
1. First we can check the cache and see if we know the IP address of the domain we are trying to reach. If we don't have it we forward the query to our ISP's local DNS server.
2. After, the local DNS server contacts our root DNS server to get back information about our domain. We are then told to contact some TLD DNS server. 
3. We contact our TLD server, it either sends back some authoritative server with information about our domain's IP or we are sent to some different intermediary server where we can ask again.
	- If we are sent to authoritative server, we are sent back some IP for our domain. The local DNS server then sends back the IP address.
	- If not we keep asking intermediary servers if they know where the domain's IP is.


DNS Records and Messages
- The DNS servers that together implement the DNS distributed database store resource records (RRs), including RRs that provide hostname-to-IP address mappings. Each DNS reply message carries a one or more DNS RRs.
- A resource record is a four-tuple that contains the following fields:
	- (Name, Value, Type, TTL)
- TTL (Time to live) how long the RR should live in the cache.
- Type:
	- If Type=A, then name is a hostname and Value is the IP address for the hostname. Thus, a Type A record provides the standard hostname-to-IP address mapping.
		- (relay1.bar.foo.com, 145.37.93.126, A)
	- If Type=NS, then Name is a domain and Value is the hostname of an authoritative DNS server, that knows how to obatain the IP addresses for host in the domain. This record is used to route DNS queries further along the query chain.
		- (foo.com, dns.foo.com, NS)
	- If Type=CNAME, then Value is a canonical hostname for the alias hostname Name. This record can provide querying hosts the canonical name for a hostname.
		- (foo.com, relay1.bar.foo.com, CNAME)
	- If Type=MX, then Value is the canonical name of a mail server that has an alias hostname Name. MX records allow the hostnames of mail servers to have simple aliases. A company can have the same aliased name for its ,mail server and 


