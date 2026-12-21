# Langwij

## Reports from the app (Trello)

Reports of faults in terms, sent from the bug report sheet of the app, are cards on the Trello board **Langwij**.

- Lists: `New` (every report lands here), `In work`, `Fixed`, `Rejected`. "New reports" are the open cards of `New`.
- Access: `front/assets/data/trello_report_access.json` (ignored by git) holds `TRELLO_REPORT_API_KEY`, `TRELLO_REPORT_API_TOKEN` and `TRELLO_REPORT_LIST_ID` (the id of `New`). The values are never printed or committed.
- Reading `New`: `GET https://api.trello.com/1/lists/<list id>/cards?fields=name,desc,shortUrl` with the header `Authorization: OAuth oauth_consumer_key="<key>", oauth_token="<token>"`.
- Whole board: `GET /1/lists/<list id>?fields=idBoard`, then `GET /1/boards/<board id>/lists` and `GET /1/boards/<board id>/cards/open`.
- A card: title `<term id> · <target> → <native>`; description: comment, word, meaning, examples, term id, app version.

Rules of work with the board:

- Trello is called only in a step of a plan that Sir Meatbag approved.
- The key, the token and the id of the list are taken from the access file by the command itself; they are never printed, repeated in a reply or committed.
- The OAuth secret of the Power-Up is not used.
- Nothing is changed on the board unless it is ordered; reading changes nothing.
- The cards are moved between the lists by Sir Meatbag himself, after he has tested the fix; Sir Tokenbag moves none.
- In Windows PowerShell 5.1, TLS 1.2 is set first (`[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12`), and an answer that is a list arrives as one object: the call is put in parentheses and piped through `ForEach-Object { $_ }` before its items are counted or filtered.

## Vocabulary

### Segments

- The general vocabulary is 25 segments named `top100`, `top200` and so on to `top2500`. The names stay, whatever a segment holds.
- `top100` holds exactly 100 cards.
- Every other segment holds 90 to 110 cards over all its decks.
- The exact count of a segment is shown with the segment in the app.
- The tools `tools/top1000/join-coca-with-dictionary.js` and `tools/top1000/check-word-list-rules.js` hold the rule.
- A word leaving a segment goes to a later segment by fit.
