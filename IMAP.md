Uses [[TCP]] obviously


While SMTP is used for transferring mail across different mail servers, IMAP is a separate protocol used for accessing the mail on the mail server. The following details are below, but a quick summary is, IMAP can be used to access the mail on the server without downloading it and everything is done by the server. For example if you delete an email on your computer, the same email should not appear if you try to access it on your phone.

TCP port 143

All messages are kept in the sever and organized in the folders
	- New messages stored in an INBOX folder
	- Users can move messages into user-created folders
Message state, organization and deletion status is synchronized between server and all clients and across session

Basically all your mail remains on the server, and you can view it / edit it using a browser or some kind of agent.

*Pros:*
- Best for people with multiple devices
- Keeping server copies as a backup
*Cons:*




2