# The Lantern Tower

**A 3D advent calendar you can give to someone.**

A lantern tower stands on a small floating island in the snow. It has 24 doors, and one of them glows open each night in December. Step through a door and you're in a cosy little room with a letter, a photo, a song or a voice note waiting for you.

You can read the public calendar, or make your own with 24 doors for someone you care about and send it to them as a single link.

**[Open The Lantern Tower →](https://latern-tower.vercel.app)**

![The Lantern Tower: walking around the tower and stepping into the first room](docs/demo.gif)


---

## How it works

**Open the calendar.** Drag to walk around the tower and tap any lit door to step inside. The Calendar button shows every date in December. Tap a date that's ready to go straight into its room, or tap a locked one to see when it opens. Each door unlocks on its own day.

**Make one for someone.** Add their name and yours, then fill as many of the 24 doors as you like. A door can hold:

| Kind | What they see |
| --- | --- |
| Letter | A paper letter. Long letters turn into pages on their own. |
| Picture | A framed photo with a caption. |
| Video or song | A YouTube video, a Spotify song or a video link. |
| Voice note | A recording of your voice, playing from a little radio in the room. |

Your work saves as you type. When you're done, you get two links:

- **The gift link** (`…#l=abcd2345`) is the one you send. It opens their tower, with nothing to install and no sign-up.
- **The private edit link** (`…#e=abcd2345.<key>`) is just for you. Open it on another phone or computer to keep editing there. Anyone who has it can edit, so keep it to yourself.

There are no accounts. Each device keeps a long secret key for the lanterns it made, and the edit link carries that key. Opening the edit link removes the key from the address bar straight away.

## Built with

- **[three.js](https://threejs.org)** for the 3D scene. It's self-hosted in `vendor/` and cached by the browser, so the island loads quickly.
- **Plain HTML, CSS and JavaScript** in one `index.html` file. There's no framework and no build step.
- **[Supabase](https://supabase.com)** to store lanterns, photos and voice notes.
- **[Vercel](https://vercel.com)** for hosting. Every push to `main` goes live on its own.

## Project layout

```
index.html                    the whole site: scene, rooms, maker and sharing
days.js                       the public calendar's 24 doors (used if the database can't be reached)
vendor/three-0.147.0.js       three.js with OrbitControls and RoundedBoxGeometry
supabase/schema.sql           tables, security rules and the functions the site calls
supabase/functions/media/     checks and stores photo and voice uploads
vercel.json                   long-term caching for vendor/
docs/                         demo video and GIF for this README
```

## Running it yourself

1. Clone the repo and serve the folder with any static server, for example `npx serve .` or `python3 -m http.server`.
2. Open it in Chrome, Edge, Safari or Firefox.
3. To try every door before its date, add `#preview` to the address.

Reading the public calendar works straight away. To save and share your own lanterns, point the site at a Supabase project:

1. Create a free Supabase project and run `supabase/schema.sql` in the SQL Editor.
2. Deploy the `media` edge function in `supabase/functions/media/`.
3. Put your project URL and publishable key into the `SUPA` setting in `index.html`.

## Editing the public calendar

The live site reads its 24 doors from the `public_days` table in Supabase, so you can change a door from the Table Editor without redeploying. `days.js` holds the same content as a fallback. Keep the two in step. Game doors (10, 16, 18 and 19) always come from `days.js`.

## Safety and limits

- Row-level security is on for every table. The public calendar is read-only.
- Creating, editing and removing a lantern all go through database functions that check the owner's key. Keys are stored only as hashes.
- New lanterns are limited to 15 a day per visitor, and edit-link checks to 30 an hour.
- Uploads accept images and audio only. Photos can be up to 1.5 MB, voice notes up to about 3 minutes, and each lantern can hold 60 files.

---

Made by [Sahithi](https://github.com/sahithi-kanjarla). If it made someone's December a little warmer, that's all it was for.
