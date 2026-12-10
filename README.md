# The Lantern Tower

**A 3D advent calendar you can give to someone.**

A lantern tower stands on a small floating island in the snow. It has 24 doors, and one of them glows open each night in December. Step through a door and you're in a cosy little room with a letter, a photo, a song or a voice note waiting for you.

You can read the public calendar, or make your own with 24 doors for someone you care about and send it to them as a single link.

**[Open The Lantern Tower →](https://latern-tower.vercel.app)**

![The Lantern Tower: walking around the tower and stepping into the first room](docs/demo.gif)

[Watch the full 30-second demo (MP4)](docs/demo.mp4)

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

The live site reads its 24 doors from the `public_days` table in Supabase, so you can change a door from the Table Editor without redeploying. `days.js` holds the same content as a fallback. Keep the two in step.

## Safety and limits

- Row-level security is on for every table. The public calendar is read-only.
- Creating, editing and removing a lantern all go through database functions that check the owner's key. Keys are stored only as hashes.
- New lanterns are limited to 15 a day per visitor, and edit-link checks to 30 an hour.
- Uploads accept images and audio only. Photos can be up to 1.5 MB, voice notes up to about 3 minutes, and each lantern can hold 60 files.

## Photo credits

The public calendar's pictures come from Wikimedia Commons. Each file page lists its author and license.

- Door 1: [Field-of-fireflies-wilkes-ecology-preserve-photo-by-tyler-savitski.jpg](https://commons.wikimedia.org/wiki/File:Field-of-fireflies-wilkes-ecology-preserve-photo-by-tyler-savitski.jpg)
- Door 2: [Glowing Christmas Tree Lights in the Winter Night.jpg](https://commons.wikimedia.org/wiki/File:Glowing_Christmas_Tree_Lights_in_the_Winter_Night.jpg)
- Door 3: [Quokka sonriendo.jpg](https://commons.wikimedia.org/wiki/File:Quokka_sonriendo.jpg)
- Door 4: [Sun shining through trees.jpg](https://commons.wikimedia.org/wiki/File:Sun_shining_through_trees.jpg)
- Door 5: [Cape Byron Lighthouse at night.jpg](https://commons.wikimedia.org/wiki/File:Cape_Byron_Lighthouse_at_night.jpg)
- Door 7: [Sunrise breaking into the forest (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Sunrise_breaking_into_the_forest_%28Unsplash%29.jpg)
- Door 8: [Dandelion seed dispersal.jpg](https://commons.wikimedia.org/wiki/File:Dandelion_seed_dispersal.jpg)
- Door 9: [Bamboo Forest, Arashiyama, Kyoto, Japan.jpg](https://commons.wikimedia.org/wiki/File:Bamboo_Forest%2C_Arashiyama%2C_Kyoto%2C_Japan.jpg)
- Door 10: [Bokeh the lights of Christmas (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Bokeh_the_lights_of_Christmas_%28Unsplash%29.jpg)
- Door 11: [Christmas Tree Lights Bokeh.jpg](https://commons.wikimedia.org/wiki/File:Christmas_Tree_Lights_Bokeh.jpg)
- Door 12: [Capybara.jpg](https://commons.wikimedia.org/wiki/File:Capybara.jpg)
- Door 13: [Kintsugi.jpg](https://commons.wikimedia.org/wiki/File:Kintsugi.jpg)
- Door 15: [Aurora borealis over Lapland (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Aurora_borealis_over_Lapland_%28Unsplash%29.jpg)
- Door 17: [Winter Cabin - Wild River State Park, Minnesota (39126789754).jpg](https://commons.wikimedia.org/wiki/File:Winter_Cabin_-_Wild_River_State_Park%2C_Minnesota_%2839126789754%29.jpg)
- Door 19: [Hot Chocolate (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Hot_Chocolate_%28Unsplash%29.jpg)
- Door 20: [Sea otters holding hands.jpg](https://commons.wikimedia.org/wiki/File:Sea_otters_holding_hands.jpg)
- Door 21: [Winter Morning Sunrise Tunnel View Yosemite Valley - Yosemite National Park (5763418254).jpg](https://commons.wikimedia.org/wiki/File:Winter_Morning_Sunrise_Tunnel_View_Yosemite_Valley_-_Yosemite_National_Park_%285763418254%29.jpg)
- Door 22: [Warm lights.jpg](https://commons.wikimedia.org/wiki/File:Warm_lights.jpg)
- Door 23: [Kitten in Slipper.jpg](https://commons.wikimedia.org/wiki/File:Kitten_in_Slipper.jpg)
- Door 24: [Snowclad houses in the night.jpg](https://commons.wikimedia.org/wiki/File:Snowclad_houses_in_the_night.jpg)

---

Made by [Sahithi Kanjarla](https://github.com/sahithi-kanjarla). If it made someone's December a little warmer, that's all it was for.
