# Collecting the forms of words

An instruction for the agent that fills in the forms of every word of the
dictionary, in all eight languages. The first segment (`top100`) is done and
serves as the model; everything after it is the job.

## 1. The goal

Each word of the app can hold, beside itself, the forms it takes: the cases
of a noun, the present of a verb, and so on. The app will show them as one
line under the word and take each of them as a right answer. The forms are
drafted here, checked by a tool, and written by that tool into the data.

## 2. The one rule

**Only the same word as it changes by case, number, gender or person.**
A word made from it is another term and is never written as a form.

| Collected | Never collected |
|---|---|
| `grad` → `grada`, `gradu`, `gradovi` | comparatives and superlatives (`better`, `best`, `hladniji`) |
| `pisati` → `pišem`, `pišeš` | ordinals (`fifth`, `peti`) |
| `man` → `men` | adverbs made from adjectives (`quickly`) |
| `get` → `got`, `got` | possessives of a pronoun (`my`, `mine`) |
| `I` → `me` | negatives and short negatives (`can't`, `nisam`) |

Nothing beyond the sets of section 4 is collected either: no past forms
where the present is taken, no cases of the plural, no plurals of adjectives.

## 3. The files

| File | What it is | May the agent edit it by hand? |
|---|---|---|
| `front/assets/data/form_schemes.json` | the sets: which forms each type holds in each language | no |
| `front/assets/data/translations/<lang>.json` | the app's words; the forms land here | no, only through the tool |
| `tools/top1000/app_data/words_<lang>.json` | the tool's drafts of some words | no, only through the tool |
| `tools/top1000/write-word-forms.js` | the tool that checks and writes forms | no |
| a batch file | the agent's own small file of drafted forms | yes; keep it outside the repository, in the session's temporary folder |

All commands below are run from the root of the repository.

## 4. The sets

`node tools/top1000/write-word-forms.js --scheme` prints them from the file,
which is the only authority. In words:

| Type | Serbian (`sr`) | Russian (`ru`) | German (`de`) | Spanish, French, Italian, Portuguese (`es fr it pt`) | English (`en`) |
|---|---|---|---|---|---|
| noun | `cases` (nom gen dat acc voc ins loc, singular), `plural` | `cases` (nom gen dat acc ins prep, singular), `plural` | `genitive`, `plural` | `plural` | `plural` |
| verb | `present` (sg1 sg2 sg3 pl1 pl2 pl3) | `present` | `present` | `present` | `past`, `participle` |
| pronoun | `cases` (gen dat acc ins), `short` (gen dat acc) | `cases` (gen dat acc ins prep) | `cases` (acc dat) | `object` (acc dat), `stressed` | `object`, `plural` |
| interrogative | `cases` (gen dat acc ins) | `cases` (gen dat acc ins prep) | `cases` (acc dat) | none | `object` |
| preposition | `variant` | `variant` | none | none | none |

- `plural` is the nominative of the plural, one form.
- `present` goes by person: I, you (one), he/she/it, we, you (many), they.
- A type that is not in the table holds no forms in that language.
- A word stored with its gender forms (`m`, `f`, `n` in its entry) shows those
  and holds nothing more; the tool refuses forms for it.
- A verb stored as an aspect pair (`imperfective`, `perfective` in its entry)
  holds one set for each of its two verbs.

## 5. How forms are written

A batch is one JSON object for one language: term id → forms.

```json
{
  "friend":  { "cases": { "nom": "prijatelj", "gen": "prijatelja", "dat": "prijatelju",
                          "acc": "prijatelja", "voc": "prijatelju", "ins": "prijateljem",
                          "loc": "prijatelju" },
               "plural": "prijatelji" },
  "to_go":   { "present": { "sg1": "idem", "sg2": "ideš", "sg3": "ide",
                            "pl1": "idemo", "pl2": "idete", "pl3": "idu" } },
  "to_buy":  { "imperfective": { "present": { "sg1": "kupujem", "sg2": "kupuješ", "sg3": "kupuje",
                                              "pl1": "kupujemo", "pl2": "kupujete", "pl3": "kupuju" } },
               "perfective":   { "present": { "sg1": "kupim", "sg2": "kupiš", "sg3": "kupi",
                                              "pl1": "kupimo", "pl2": "kupite", "pl3": "kupe" } } },
  "he":      { "cases": { "gen": "njega", "dat": "njemu", "acc": "njega", "ins": ["njim", "njime"] },
               "short": { "gen": "ga", "dat": "mu", "acc": "ga" } },
  "food":    { "cases": { "nom": "hrana", "gen": "hrane", "dat": "hrani", "acc": "hranu",
                          "voc": "hrano", "ins": "hranom", "loc": "hrani" },
               "plural": null },
  "where":   null
}
```

- Every group of the word's set must stand there, with every slot.
- A form is a **text**.
- A form is a **list of texts** when the word has two shapes for it
  (`["njim", "njime"]`, `["got", "gotten"]`).
- A form is **null** when the word lacks it (`"plural": null`).
- A whole group with slots is **null** when the word lacks all of it.
- The whole word is **null** when it has no forms at all. A set in which
  nothing is filled is refused: write null for the word instead.
- Null always means "looked at, has none". A word that is not done yet is
  simply left out of the batch.

The eight batches of the first segment are the model. Their content is now in
the entries of the `top100` words of every `translations/<lang>.json`.

## 6. Hard cases

| Case | What to write | Example |
|---|---|---|
| The form exists and is spelled like the word | write it all the same | German `Badezimmer` → plural `Badezimmer`; English `you` → object `you` |
| The word names a mass, and its plural is not in everyday use | plural null | English `water`, Serbian `hrana` |
| The word is plural already | its cases are those of the plural; `plural` null. With a set of `plural` alone: null for the word | Russian `деньги`, French `espèces` |
| The word never changes | null for the word | Russian `кофе` |
| The entry holds two words with a slash | a list with the form of each, in the same order | `to stay / to remain` → past `["stayed", "remained"]` |
| The word has several parts | change it as a whole | `tengo que`, `ai besoin de`, `had to`, `salles de bain` |
| The verb carries a reflexive part | keep it in every form | `sviđam se`, `me quedo` |
| English verb | forms without `to` | `to go` → `went`, `gone` |
| The verb lacks some persons | null in those slots | Russian `быть`: only sg3 `есть` |
| A perfective verb of Serbian or Russian | the forms built like a present, though they speak of the future | `kupim`, `куплю` |
| The noun names a person or an animal | accusative as the genitive, where the language does so | `doktora`, `врача` |
| A pronoun or interrogative that takes no forms of the set | null for the word | `my`, `where`, `mein` |
| A word of the type "verb" that does not change by person | null for the word, and name it in the final report | Russian `должен` |

Language notes:
- **Serbian**: Latin script, the spelling the word file uses. The `nom` of
  the cases must repeat the word exactly. Give the vocative the grammar
  gives, also for things.
- **Russian**: write `ё` where it stands. The `nom` must repeat the word
  exactly.
- **German**: nouns without the article. The genitive of a feminine noun is
  the word itself; write it.
- **Spanish, French, Italian, Portuguese**: verb forms without the subject
  pronoun (`ai`, not `j'ai`); pronouns as `object.acc`, `object.dat`
  (unstressed) and `stressed` (after a preposition).
- **English**: a pronoun holds `object` (`I` → `me`) and `plural`
  (`this` → `these`); null in the one it lacks.

**Never guess.** A form the agent is not sure of is not written. The word
is left out of the batch and named in the final report as doubtful.

## 7. The working loop

Work segment by segment, in the order of the word list (`top200`, `top300`, ...),
one language at a time within a segment; the terms outside the word list come
last. Keep a batch at 25 words or fewer.

1. See what is left:
   `node tools/top1000/write-word-forms.js --report`
   or for one language and segment:
   `node tools/top1000/write-word-forms.js --report --language sr --segment top200`
2. Take the next words of one language:
   `node tools/top1000/write-word-forms.js --todo 25 --language sr`
   Each line reads: term id | type | segment | the word | the groups to fill.
3. Write the batch file for exactly those words.
4. Check it; nothing is written:
   `node tools/top1000/write-word-forms.js --language sr --batch <file> --check-only`
5. Mend every fault the tool names and check again, until it prints
   `all <n> words of the batch are right`.
6. Write it:
   `node tools/top1000/write-word-forms.js --language sr --batch <file>`
7. After the last batch of a language in a segment, confirm the drafts still
   stand:
   `node tools/top1000/write-app-data.js --check-only`
   It must print `nothing is missing, and every drafted entry has the right shape`.

What the tool says when it refuses a word:

| Message | Meaning |
|---|---|
| `lacks <names>` | a group or a slot of the set is missing |
| `holds the unknown <names>` | a group or a slot that the set does not have |
| `... is not the word itself` | the `nom` does not repeat the word of the entry |
| `holds no form at all: write null for the word` | every form is null; the word itself must be null |
| `... holds nothing: write null for the group` | every slot of a group is null; the group must be null |
| `is of a type that holds no forms in this language` | leave the word out |
| `is stored with its gender forms and holds no others` | leave the word out |
| `has no entry in this language` | leave the word out and name it in the final report |

## 8. What is never done

- No hand edit of the files of section 3 that are marked "no".
- `write-app-data.js` is run **only** with `--check-only`. Without that flag
  it rewrites the app's data and must never be run here.
- No change to the sets. A word the sets do not fit is written as null and
  named in the final report.
- No git command that changes anything; no change to any other file of the
  repository.

## 9. The final report

When the session ends, hand Sir Meatbag:
- the output of `node tools/top1000/write-word-forms.js --report`;
- the doubtful words: language, term id, the word, and what the doubt is;
- the words written as null although they change in a way the sets do not
  cover.
