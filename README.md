# IMVU-Room-Bot

Prototipo originale che unisce i tre progetti IMVU:

1. **Musica** — coda YouTube, richieste e comandi chat.
2. **Controllo chat** — benvenuto, regole, anti-flood, messaggi ripetuti, parole vietate, avvisi e sondaggi.
3. **Controllo persone** — presenze, entrate/uscite, watchlist, statistiche visitatore e cambi nome.

Il modello funzionale è ispirato ai bot stanza come Catvu, ma l'implementazione attuale usa lo **scripting ufficiale IMVU per Live Room** documentato in [`imvu/imvu-scripting-docs`](https://github.com/imvu/imvu-scripting-docs). Non contiene codice, testi o marchi Catvu.

## Stato al 26 dicembre 2026

- Account bot dedicato creato: [TaeRoomBot](https://it.imvu.com/next/av/TaeRoomBot/) (CID `394886583`).
- Accesso verificato nel browser; account senza VIP e senza Access Pass.
- Bio inglese preparata, entro il limite di 100 caratteri: `💊 Tae Takemi — room assistant bot. Music requests, chat help & moderation. Type !help. IT / EN`
- Il collegamento con l'account principale e la stanza di destinazione non è ancora stato fatto.
- Il controllore sempre acceso per l'account bot non è ancora stato costruito; gli script Lua in questo repository restano il prototipo ufficiale per Live Room.

Prossimi passi, quando il progetto riprende:

1. Collegare TaeRoomBot all'account principale e alla stanza scelta.
2. Renderla moderatrice e verificare ingresso, permanenza e scrittura in chat.
3. Costruire e provare il controllore per comandi, musica/radio, moderazione e presenze.
4. Valutare hosting sempre acceso solo dopo una prova riuscita nella stanza.

## Prima prova obbligatoria

Prima del bot completo installa [`scripts/diagnostic.lua`](scripts/diagnostic.lua):

1. Apri la Live Room in IMVU Web.
2. Entra in modalità decorazione e premi `</>`.
3. Crea un nuovo room script.
4. Incolla `diagnostic.lua`, salva e premi Play.
5. Nel log deve comparire `DIAGNOSTICA AVVIATA`.
6. In chat prova `!ping`, `!who`, `!screen` e `!test`.

Interpretazione:

- **Non vedi `</>`**: account o stanza non sono abilitati allo scripting alpha/VIP.
- **Lo script non parte**: controlla gli errori nel log scripting.
- **`!ping` non risponde**: lo script non è avviato o non riceve gli eventi chat.
- **Lo schermo non compare**: nodo, coordinate o PID vanno adattati alla stanza.
- **Lo schermo compare ma il video resta nero**: il video può essere bloccato da licenza, paese, dispositivo o client. La documentazione IMVU avverte che i video YouTube incorporati non funzionano per tutti gli ospiti.

## Bot completo

Configura la tabella `CONFIG` in [`scripts/room-bot.lua`](scripts/room-bot.lua), poi incolla lo script nella Live Room.

Comandi per tutti:

- `!help`
- `!rules`
- `!queue`
- `!add <link YouTube>`
- `!who`
- `!stats`
- `!ping`

Comandi per proprietario e moderatori CID autorizzati:

- `!play`, `!pause`, `!next`, `!stop`
- `!volume 0-100`
- `!watch`
- `!poll domanda|opzione1|opzione2`
- `!remove <CID>`

## Limiti reali dello scripting ufficiale

- Funziona solo in una **Live Room** abilitata allo scripting alpha, descritto da IMVU come VIP-only.
- La musica usa YouTube incorporato su arredi compatibili; non è uno stream radio e non ritrasmette Spotify.
- Lo script vede chat e persone **solo nella stanza in cui è installato**. Con lo stesso script in più tue stanze e `dataScope = "account"`, può condividere i record visitatore tra quelle stanze.
- Non può seguire una persona in stanze altrui, leggere DM o sapere dove si trova fuori dalle tue stanze scriptate.
- Non può cancellare messaggi, silenziare utenti o espellerli completamente dalla stanza. Può avvisare e rimuovere l'avatar dalla scena, trasformandolo in spettatore.
- I dati persistenti dipendono da `data.load` / `data.save`, che IMVU descrive come funzione in sviluppo e non disponibile a tutti.

## Differenza rispetto a Catvu

Catvu usa un account bot separato che entra nella stanza e un server esterno sempre acceso; il suo tracker/radar lavora anche fuori dalla stanza. Questa parte non è fornita dal GitHub ufficiale IMVU e richiederebbe automazione non ufficiale dell'account, con rischio di limitazioni o ban.

TaeRoomBot è stata creata per esplorare quella direzione, ma al momento questo repository contiene solo il prototipo Lua ufficiale. Nessuna credenziale è inclusa nel codice o nella documentazione.

## English summary

IMVU-Room-Bot is an original prototype combining music, chat moderation, and people presence/watchlist features in one official IMVU Live Room Lua script. Run `scripts/diagnostic.lua` first to verify scripting access, chat events, screen placement, and embedded YouTube playback. The official API only works inside enabled Live Rooms and cannot track people in other rooms or read private messages.

[![🥟 Buy me a Panzerotto](https://img.shields.io/badge/%F0%9F%A5%9F_Buy_me_a_Panzerotto-7c3aed?style=for-the-badge)](https://buymeacoffee.com/sciascillo)
