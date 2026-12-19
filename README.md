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
- Every other segment holds 90 to 110 cards over all its decks. Sir Meatbag set this on 2026-12-19 and lifted the earlier limit of exactly 100.
- The exact count of a segment is shown with the segment in the app.
- The tools `tools/top1000/join-coca-with-dictionary.js` and `tools/top1000/check-word-list-rules.js` hold the rule.
- A word leaving a segment goes to a later segment by fit.

### How the early words are chosen

- The words of the early segments are picked by their use to a beginner traveller, judged word by word by Sir Meatbag. The frequency rank alone is never a reason. In his words, "by" or "about" or "at" "doesnt look like essentials words to me": the first hundred must be words a beginner nomad can use at once.
- A seat of an early segment is never filled by rank. Candidates are proposed with a use phrase and picked by number. They are shown as a table: number, word, present position, comment.
- The record of 2026-11-21. Of the 28 words that had entered Top 100 on COCA rank alone, Sir Meatbag rejected 14: of, to, that (as conjunction), for, at, from, by, as, on, but, to say, all, the second "that", his. He seated 14 he picked himself: how, when, to buy, to give, to take, to have to, to find, to stay, to ask, to think, friend, to use, phone, to like. He kept: with, not, and, or, if, in, to be, to do, to know, to have, to get, can, my, your.
- Observed by Sir Tokenbag in that choice, not stated as a rule: verbs and question words were taken, most extra nouns passed over, grammar glue rejected.
- Before `tools/top1000/write-app-data.js` is run, `tools/top1000/carry-admin-edits-into-lists.js` runs first; otherwise the order and the corrections made in the admin are overwritten.

### The example of a term

A term's `note` in `front/assets/data/translations/<language>.json` is the example the app shows under the label "Example:".

- Always one short sentence, at most seven words, never a bare hint. It shows which meaning of the word the card teaches. In Sir Meatbag's words: "Same words can have different meaning in differnt context and note should kill it".
- The term's own word is marked with asterisks in the text (`I *want* water.`), and the app draws the marked part bold: "I want in text match of the word to be bolded". The form in the sentence may differ from the card's form (voda, vodu), and a word in two parts is marked twice.
- The sentence uses the word of that language's own card, with its own aspect or register. Where that word cannot say the shared situation, the language gets its own sentence.
- The same situation across the languages, where the languages allow.
- Two cards that share one word in a language (Serbian "ne", German "sie", French "ce") get examples that tell them apart.
- Spanish opens questions and exclamations with ¿ and ¡; French has a no-break space before ? and !.
- Sir Meatbag set these rules on 2026-11-21 and approved the result ("Good examples! Wow!") for Top 100 in English, Serbian and Russian; the other five languages were then written by the same rules. Later segments and corrections follow them too.
- State of 2026-11-21: the examples of the segments after Top 100 were still old hints or missing.
- After examples are written into the translation files, `tools/top1000/carry-admin-edits-into-lists.js` is run.
- Examples are shown for review as tables.
