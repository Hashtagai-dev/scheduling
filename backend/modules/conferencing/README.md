# conferencing module

**Owns:** video links (`booking_references` video kind).

- **Google Meet:** created through the Google event's `conferenceData.createRequest`.
- **Microsoft Teams:** `isOnlineMeeting: true` on the Graph event.
- **Zoom:** its own OAuth app, `POST /users/me/meetings`.
- **Daily / Jitsi:** generate a room URL.
- The link is added to the booking and to the emails. On cancel, the meeting is deleted when the provider supports it.
