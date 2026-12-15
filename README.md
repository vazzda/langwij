# Langwij

## Reports from the app (Trello)

Reports of faults in terms, sent from the bug report sheet of the app, are cards on the Trello board **Langwij**.

- Lists: `New` (every report lands here), `In work`, `Fixed`, `Rejected`. "New reports" are the open cards of `New`.
- Access: `front/assets/data/trello_report_access.json` (ignored by git) holds `TRELLO_REPORT_API_KEY`, `TRELLO_REPORT_API_TOKEN` and `TRELLO_REPORT_LIST_ID` (the id of `New`). The values are never printed or committed.
- Reading `New`: `GET https://api.trello.com/1/lists/<list id>/cards?fields=name,desc,shortUrl` with the header `Authorization: OAuth oauth_consumer_key="<key>", oauth_token="<token>"`.
- Whole board: `GET /1/lists/<list id>?fields=idBoard`, then `GET /1/boards/<board id>/lists` and `GET /1/boards/<board id>/cards/open`.
- A card: title `<term id> · <target> → <native>`; description: comment, word, meaning, examples, term id, app version.
