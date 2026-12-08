# The Lantern Tower

A 3D advent calendar. A lantern tower stands on a floating winter island, and one of its 24 doors glows open every night in December. Step through a door and you're inside a cosy room with something waiting for you.

Open `index.html` in Chrome, Edge, Safari or Firefox. It needs an internet connection, because the 3D library (three.js) and the fonts load from the web.

## What's on the landing page

The page opens on the floating island under a violet night sky, with two options:

- **Open the calendar** shows the 24 days written in `days.js`.
- **Make one for someone** lets anyone write their own 24 doors and send them as a gift.

Click "The Lantern Tower" in the top corner at any time to come back here.

## Inside the calendar

- Drag to walk around the tower and tap a door to step inside.
- The **Calendar** button opens a December date grid. Tap a ready date to go into that room, or a locked date to fly to its door and see when it opens.
- Doors open on their own date. To try every door early, add `#preview` to the address, for example `index.html#preview`.

Each door holds one of four things:

| Kind | In the room |
| --- | --- |
| Letter | A paper letter card. Long letters split into pages, with Next and Back. |
| Photo | A framed picture with a caption. |
| Video | A YouTube video, a Spotify song, or a video link. |
| Voice | A voice note with a play button, and a little radio in the room. |

Each opened door shows a small peek of what was inside: a framed print, an envelope, a record, a screen or a radio.

## Filling in your own days

Edit `days.js` in any text editor. The notes at the top explain each field: `kind`, `title`, `message`, `photo`, `link` and `audio`. `to` and `from` set the names on the plaque.

## Making one for someone

"Make one for someone" opens the maker. It has three screens:

- **Your lanterns**: every lantern made on this device, with Edit, Copy link and Remove.
- **The editor**: pick a door and write a letter, add a photo, a video or song link, or record a voice note. It saves online as you type.
- **Share**: a short link like `…#l=abcd2345` to send. Whoever opens it gets the tower, no app or sign-up. You can also set a 6-digit PIN, so you can edit the lantern from another device by pasting the link and the PIN.

There are no accounts. Each device keeps a long secret key for the lanterns it made. The PIN only lets another device get its own key, and five wrong PINs lock it for 15 minutes.

## Online storage (Supabase, free plan)

Lanterns, photos and voice notes are stored in a free Supabase project. The setup is in `supabase/`:

- `supabase/schema.sql`: tables, security rules and the functions the site calls.
- `supabase/functions/media/index.ts`: checks and stores photo and voice uploads. Photos up to 1.5 MB, voice notes up to about 3 minutes, 60 files per lantern. New uploads stop at 900 MB with "The tower is full for now".

To change the public calendar, open the `public_days` table in the Supabase Table Editor and edit a day. The site reads it on load. `days.js` is only the fallback when the database can't be reached.

## Putting it online (free)

Deploy this folder as a static site on Vercel, Netlify or Cloudflare Pages. There is no build step. Test saving and sharing on the online site rather than a file opened from your computer.
