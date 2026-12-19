'use strict';

// Checks the forms drafted for words against the sets of the languages and
// writes them into the entries of those words.
//
// The sets live in front/assets/data/form_schemes.json: for each language and
// each type of word, the groups of forms a word holds beside itself. A batch
// is a small JSON file for one language: { "<term id>": <forms>, ... }, where
// the forms are an object with one key for each group of the word's set, or
// null for a word that has no forms at all. Inside, a form is a text, a list
// of texts when the word has two shapes for it, or null when the word lacks it.
//
// Nothing is written while one word of the batch is at fault. A right batch is
// written into the app's file of the language and, for a word the drafts hold,
// into app_data/words_<language>.json too, so that write-app-data.js does not
// drop the forms on its next run.
//
// Usage: node write-word-forms.js --scheme
//        node write-word-forms.js --report [--language <code>] [--segment <id>]
//        node write-word-forms.js --todo <count> --language <code> [--segment <id>]
//        node write-word-forms.js --language <code> --batch <file> [--check-only]
//        every form takes [--data <dir>] [--lists <dir>]

const fs = require('fs');
const path = require('path');
const inventory = require('./print-segment-inventory.js');
const join = require('./join-coca-with-dictionary.js');
const writer = require('./write-app-data.js');

const { EntryKey } = writer;
const { ListColumn } = join;

const FORM_SCHEMES_FILE_NAME = 'form_schemes.json';
const DICTIONARY_FILE_NAME = 'dictionary.json';
const TRANSLATIONS_DIRECTORY_NAME = 'translations';
const TRANSLATION_FILE_EXTENSION = '.json';
const SEGMENT_LABEL_OUTSIDE_LIST = '(outside the word list)';
const LACKING_WORDS_PRINT_LIMIT = 20;
const REFUSED_EXIT_CODE = 1;
const MIN_SHAPES_OF_ONE_FORM = 2;

// The keys of the file of sets. Beside them a type and a group carry settings
// of the line the app draws; the tool reads only what a set holds.
const SchemeKey = Object.freeze({
  languages: 'languages',
  groups: 'groups',
  group: 'group',
  slots: 'slots',
  slotOfWord: 'slotOfWord',
});
const SetKind = Object.freeze({ none: 'none', single: 'single', pair: 'pair' });
const Mode = Object.freeze({ scheme: 'scheme', report: 'report', todo: 'todo', batch: 'batch' });
const PAIR_KEYS = Object.freeze([EntryKey.imperfective, EntryKey.perfective]);

// ------------------------------------------------------------------- reading

function isPlainObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

function isFilledText(value) {
  return typeof value === 'string' && value.trim() !== '';
}

// The groups of every type of every language, as the file holds them:
// language code -> type -> groups. A file that does not keep to its own layout
// stops the tool.
function readFormSchemes(dataDirectory) {
  const schemesPath = path.join(dataDirectory, FORM_SCHEMES_FILE_NAME);
  const languages = writer.readJsonFile(schemesPath)[SchemeKey.languages];
  if (!isPlainObject(languages)) throw new Error(`${FORM_SCHEMES_FILE_NAME}: no "${SchemeKey.languages}" object`);
  const groupsByPosByLanguage = {};
  for (const [languageCode, typesByPos] of Object.entries(languages)) {
    if (!isPlainObject(typesByPos)) throw new Error(`${FORM_SCHEMES_FILE_NAME}: "${languageCode}" is not an object`);
    groupsByPosByLanguage[languageCode] = {};
    for (const [pos, type] of Object.entries(typesByPos)) {
      const place = `${FORM_SCHEMES_FILE_NAME}: ${languageCode} ${pos}`;
      if (!isPlainObject(type)) throw new Error(`${place} is not an object`);
      const groups = type[SchemeKey.groups];
      if (!Array.isArray(groups) || groups.length === 0) throw new Error(`${place} lists no groups`);
      groupsByPosByLanguage[languageCode][pos] = groups;
      for (const group of groups) {
        if (!isPlainObject(group) || !isFilledText(group[SchemeKey.group])) throw new Error(`${place} holds a group without a name`);
        const slots = group[SchemeKey.slots];
        if (slots !== undefined && (!Array.isArray(slots) || slots.length === 0 || !slots.every(isFilledText))) {
          throw new Error(`${place} ${group[SchemeKey.group]}: the slots are not a list of names`);
        }
        const slotOfWord = group[SchemeKey.slotOfWord];
        if (slotOfWord !== undefined && !(slots || []).includes(slotOfWord)) {
          throw new Error(`${place} ${group[SchemeKey.group]}: "${slotOfWord}" is not one of its slots`);
        }
      }
    }
  }
  return groupsByPosByLanguage;
}

// Every word of the dictionary with its type and its segment: the words of the
// word list first, in the list's order, then the terms the list does not hold.
function readWordsInListOrder(dataDirectory, listsDirectory) {
  const terms = writer.readJsonFile(path.join(dataDirectory, DICTIONARY_FILE_NAME)).terms;
  const words = [];
  const seenTermIds = new Set();
  for (const record of join.readCsvRecords(path.join(listsDirectory, join.WORD_LIST_FILE_NAME))) {
    const termId = record[ListColumn.termId];
    if (seenTermIds.has(termId) || !(termId in terms)) continue;
    seenTermIds.add(termId);
    words.push({ termId, pos: terms[termId].pos, segment: record[ListColumn.segment] });
  }
  for (const [termId, term] of Object.entries(terms)) {
    if (!seenTermIds.has(termId)) words.push({ termId, pos: term.pos, segment: SEGMENT_LABEL_OUTSIDE_LIST });
  }
  return words;
}

function resolveTranslationPath(dataDirectory, languageCode) {
  return path.join(dataDirectory, TRANSLATIONS_DIRECTORY_NAME, `${languageCode}${TRANSLATION_FILE_EXTENSION}`);
}

function readEntriesOfLanguage(dataDirectory, languageCode) {
  const translationPath = resolveTranslationPath(dataDirectory, languageCode);
  if (!fs.existsSync(translationPath)) throw new Error(`no word file for the language "${languageCode}"`);
  return writer.readJsonFile(translationPath);
}

// ------------------------------------------------------------------ checking

// The set an entry is to hold: none for a type without forms in the language
// and for a word stored with its gender forms, one set for a single word, one
// set for each verb of an aspect pair.
function findSetOfEntry(schemes, languageCode, pos, entry) {
  const groups = (schemes[languageCode] || {})[pos];
  if (groups === undefined || EntryKey.masculine in entry) return { kind: SetKind.none, groups: [] };
  if (EntryKey.imperfective in entry) return { kind: SetKind.pair, groups };
  return { kind: SetKind.single, groups };
}

// Says what is wrong with one form; an empty text means it is right.
function describeFaultOfForm(form) {
  if (form === null || isFilledText(form)) return '';
  if (!Array.isArray(form)) return 'is neither a text, a list of texts nor null';
  if (form.length < MIN_SHAPES_OF_ONE_FORM || !form.every(isFilledText)) return 'is a list that does not hold two or more texts';
  return new Set(form).size === form.length ? '' : 'is a list that repeats a text';
}

function describeFaultOfKeys(holder, expectedKeys) {
  const unknownKeys = Object.keys(holder).filter((key) => !expectedKeys.includes(key));
  if (unknownKeys.length > 0) return `holds the unknown ${unknownKeys.join(', ')}`;
  const lackingKeys = expectedKeys.filter((key) => !(key in holder));
  return lackingKeys.length > 0 ? `lacks ${lackingKeys.join(', ')}` : '';
}

function holdsForm(form, text) {
  return Array.isArray(form) ? form.includes(text) : form === text;
}

// Says what is wrong with the forms of one word against the groups of its
// set; an empty text means they are right. Every group must stand there, a
// group with slots as an object of all its slots or as null. A set in which
// nothing is filled belongs to no word: such a word is written as null.
function describeFaultOfGroups(forms, groups, word) {
  if (!isPlainObject(forms)) return 'is not an object of groups';
  const keysFault = describeFaultOfKeys(forms, groups.map((group) => group[SchemeKey.group]));
  if (keysFault !== '') return keysFault;
  let filledFormCount = 0;
  for (const group of groups) {
    const groupName = group[SchemeKey.group];
    const slots = group[SchemeKey.slots];
    const held = forms[groupName];
    if (slots === undefined) {
      const fault = describeFaultOfForm(held);
      if (fault !== '') return `${groupName} ${fault}`;
      if (held !== null) filledFormCount += 1;
      continue;
    }
    if (held === null) continue;
    if (!isPlainObject(held)) return `${groupName} is neither an object of its slots nor null`;
    const slotsFault = describeFaultOfKeys(held, slots);
    if (slotsFault !== '') return `${groupName} ${slotsFault}`;
    for (const slot of slots) {
      const fault = describeFaultOfForm(held[slot]);
      if (fault !== '') return `${groupName}.${slot} ${fault}`;
      if (held[slot] !== null) filledFormCount += 1;
    }
    if (slots.every((slot) => held[slot] === null)) return `${groupName} holds nothing: write null for the group`;
    const slotOfWord = group[SchemeKey.slotOfWord];
    if (slotOfWord !== undefined && !holdsForm(held[slotOfWord], word)) {
      return `${groupName}.${slotOfWord} is not the word itself, "${word}"`;
    }
  }
  return filledFormCount === 0 ? 'holds no form at all: write null for the word' : '';
}

// Says what is wrong with the forms drafted for an entry; an empty text means
// they are right. Null stands for a word without forms.
function describeFaultOfForms(forms, formSet, entry) {
  if (formSet.kind === SetKind.none) {
    return EntryKey.masculine in entry
      ? 'is stored with its gender forms and holds no others'
      : 'is of a type that holds no forms in this language';
  }
  if (forms === null) return '';
  if (formSet.kind === SetKind.single) return describeFaultOfGroups(forms, formSet.groups, entry[EntryKey.text]);
  if (!isPlainObject(forms)) return 'is not an object of the two verbs of the pair';
  const keysFault = describeFaultOfKeys(forms, PAIR_KEYS);
  if (keysFault !== '') return keysFault;
  if (PAIR_KEYS.every((key) => forms[key] === null)) return 'holds no form at all: write null for the word';
  for (const key of PAIR_KEYS) {
    if (forms[key] === null) continue;
    const fault = describeFaultOfGroups(forms[key], formSet.groups, entry[key]);
    if (fault !== '') return `${key}: ${fault}`;
  }
  return '';
}

// ----------------------------------------------------------------- reporting

function describeGroups(groups) {
  return groups
    .map((group) => (group[SchemeKey.slots] === undefined
      ? group[SchemeKey.group]
      : `${group[SchemeKey.group]}(${group[SchemeKey.slots].join(',')})`))
    .join(' ');
}

function describeWordOfEntry(entry) {
  return EntryKey.imperfective in entry
    ? `${EntryKey.imperfective}: ${entry[EntryKey.imperfective]}, ${EntryKey.perfective}: ${entry[EntryKey.perfective]}`
    : entry[EntryKey.text];
}

function printSchemes(schemes) {
  for (const [languageCode, groupsByPos] of Object.entries(schemes)) {
    for (const [pos, groups] of Object.entries(groupsByPos)) {
      console.log(`${languageCode} ${pos}: ${describeGroups(groups)}`);
    }
  }
}

// The words of one language that are to hold forms, each with its entry and
// its set, in the order of the word list. A word the language has no entry
// for is passed over: it has nothing the forms could belong to.
function collectWordsWithSets(words, entries, schemes, languageCode, segmentId) {
  const wordsWithSets = [];
  for (const word of words) {
    if (segmentId !== null && word.segment !== segmentId) continue;
    const entry = entries[word.termId];
    if (!isPlainObject(entry)) continue;
    const formSet = findSetOfEntry(schemes, languageCode, word.pos, entry);
    if (formSet.kind !== SetKind.none) wordsWithSets.push({ ...word, entry, formSet });
  }
  return wordsWithSets;
}

function printReport(words, schemes, options) {
  const languageCodes = options.languageCode === null ? Object.keys(schemes) : [options.languageCode];
  for (const languageCode of languageCodes) {
    const entries = readEntriesOfLanguage(options.dataDirectory, languageCode);
    const wordsWithSets = collectWordsWithSets(words, entries, schemes, languageCode, options.segmentId);
    const lackingTermIds = wordsWithSets.filter((word) => !(EntryKey.forms in word.entry)).map((word) => word.termId);
    const place = options.segmentId === null ? languageCode : `${languageCode} ${options.segmentId}`;
    const heldCount = wordsWithSets.length - lackingTermIds.length;
    if (lackingTermIds.length === 0) {
      console.log(`${place}: all ${wordsWithSets.length} words hold their forms`);
      continue;
    }
    const shown = lackingTermIds.slice(0, LACKING_WORDS_PRINT_LIMIT).join(' ');
    console.log(
      `${place}: ${heldCount} of ${wordsWithSets.length} words hold their forms; lacking ${lackingTermIds.length} ` +
        `(${shown}${lackingTermIds.length > LACKING_WORDS_PRINT_LIMIT ? ' ...' : ''})`,
    );
  }
}

// The next words of a language that lack their forms, one line for each:
// term id, type, segment, the word, and the groups it is to hold.
function printTodo(words, schemes, options) {
  const entries = readEntriesOfLanguage(options.dataDirectory, options.languageCode);
  const lackingWords = collectWordsWithSets(words, entries, schemes, options.languageCode, options.segmentId)
    .filter((word) => !(EntryKey.forms in word.entry));
  for (const word of lackingWords.slice(0, options.todoCount)) {
    const groupsText = describeGroups(word.formSet.groups);
    const setText = word.formSet.kind === SetKind.pair ? `for each verb: ${groupsText}` : groupsText;
    console.log(`${word.termId} | ${word.pos} | ${word.segment} | ${describeWordOfEntry(word.entry)} | ${setText}`);
  }
  console.log(`shown ${Math.min(options.todoCount, lackingWords.length)} of ${lackingWords.length} words that lack their forms`);
}

// ------------------------------------------------------------------- writing

// The entry with its forms set: the forms stand after the entry's other
// fields and before its note.
function buildEntryWithForms(entry, forms) {
  const entryWithForms = {};
  for (const [key, value] of Object.entries(entry)) {
    if (key !== EntryKey.forms && key !== EntryKey.note) entryWithForms[key] = value;
  }
  entryWithForms[EntryKey.forms] = forms;
  if (EntryKey.note in entry) entryWithForms[EntryKey.note] = entry[EntryKey.note];
  return entryWithForms;
}

function checkAndWriteBatch(words, schemes, options) {
  const batch = writer.readJsonFile(options.batchPath);
  if (!isPlainObject(batch)) throw new Error('the batch is not an object of term ids');
  const translationPath = resolveTranslationPath(options.dataDirectory, options.languageCode);
  const entries = readEntriesOfLanguage(options.dataDirectory, options.languageCode);
  const posByTermId = new Map(words.map((word) => [word.termId, word.pos]));

  const faults = [];
  for (const [termId, forms] of Object.entries(batch)) {
    if (!posByTermId.has(termId)) {
      faults.push(`${termId}[is not a term of the dictionary]`);
    } else if (!isPlainObject(entries[termId])) {
      faults.push(`${termId}[has no entry in this language]`);
    } else {
      const formSet = findSetOfEntry(schemes, options.languageCode, posByTermId.get(termId), entries[termId]);
      const fault = describeFaultOfForms(forms, formSet, entries[termId]);
      if (fault !== '') faults.push(`${termId}[${fault}]`);
    }
  }

  const batchSize = Object.keys(batch).length;
  if (faults.length > 0) {
    console.log(`${options.languageCode}: ${faults.length} of ${batchSize} words AT FAULT:`);
    for (const fault of faults) console.log(`  ${fault}`);
    console.log('NOT WRITTEN');
    process.exitCode = REFUSED_EXIT_CODE;
    return;
  }
  console.log(`${options.languageCode}: all ${batchSize} words of the batch are right`);
  if (options.isCheckOnly) return;

  const draftPath = writer.resolveWordDraftPath(
    path.join(options.listsDirectory, writer.DRAFTS_DIRECTORY_NAME),
    options.languageCode,
  );
  const draftEntries = fs.existsSync(draftPath) ? writer.readJsonFile(draftPath) : {};
  let draftedWordCount = 0;
  for (const [termId, forms] of Object.entries(batch)) {
    entries[termId] = buildEntryWithForms(entries[termId], forms);
    if (termId in draftEntries) {
      draftEntries[termId] = buildEntryWithForms(draftEntries[termId], forms);
      draftedWordCount += 1;
    }
  }
  writer.writeJsonFileInAppLayout(translationPath, entries);
  if (draftedWordCount > 0) writer.writeJsonFileInAppLayout(draftPath, draftEntries);
  console.log(`WRITTEN: ${batchSize} words into the app's file, ${draftedWordCount} of them into the draft too`);
}

// ---------------------------------------------------------------------- main

function parseCommandLineOptions(argumentList) {
  const options = {
    mode: null,
    languageCode: null,
    segmentId: null,
    batchPath: null,
    todoCount: 0,
    isCheckOnly: false,
    dataDirectory: inventory.DEFAULT_DATA_DIRECTORY,
    listsDirectory: join.DEFAULT_LISTS_DIRECTORY,
  };
  const valueKeyByFlag = {
    '--language': 'languageCode',
    '--segment': 'segmentId',
    '--batch': 'batchPath',
    '--data': 'dataDirectory',
    '--lists': 'listsDirectory',
  };
  for (let index = 0; index < argumentList.length; index += 1) {
    const flag = argumentList[index];
    if (flag === '--scheme') {
      options.mode = Mode.scheme;
    } else if (flag === '--report') {
      options.mode = Mode.report;
    } else if (flag === '--check-only') {
      options.isCheckOnly = true;
    } else if (flag === '--todo') {
      options.mode = Mode.todo;
      options.todoCount = Number(argumentList[index + 1]);
      index += 1;
    } else if (flag in valueKeyByFlag) {
      options[valueKeyByFlag[flag]] = argumentList[index + 1];
      index += 1;
    } else {
      throw new Error(`unknown option "${flag}"`);
    }
  }
  if (options.mode === null && options.batchPath !== null) options.mode = Mode.batch;
  if (options.mode === null) throw new Error('name what to do: --scheme, --report, --todo <count> or --batch <file>');
  if (options.mode === Mode.todo && !(Number.isInteger(options.todoCount) && options.todoCount > 0)) {
    throw new Error('--todo needs a count above zero');
  }
  if ((options.mode === Mode.todo || options.mode === Mode.batch) && options.languageCode === null) {
    throw new Error('name the language: --language <code>');
  }
  return options;
}

function runWordFormsTool(options) {
  const schemes = readFormSchemes(options.dataDirectory);
  if (options.mode === Mode.scheme) {
    printSchemes(schemes);
    return;
  }
  if (options.languageCode !== null && !(options.languageCode in schemes)) {
    throw new Error(`the sets name no language "${options.languageCode}"`);
  }
  const words = readWordsInListOrder(options.dataDirectory, options.listsDirectory);
  if (options.mode === Mode.report) printReport(words, schemes, options);
  if (options.mode === Mode.todo) printTodo(words, schemes, options);
  if (options.mode === Mode.batch) checkAndWriteBatch(words, schemes, options);
}

if (require.main === module) {
  runWordFormsTool(parseCommandLineOptions(process.argv.slice(2)));
}

module.exports = {
  FORM_SCHEMES_FILE_NAME,
  readFormSchemes,
  findSetOfEntry,
  describeFaultOfForms,
};
