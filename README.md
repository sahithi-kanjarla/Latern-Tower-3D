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

## Photo credits

The public lantern's pictures come from Wikimedia Commons and are stored in the Supabase `media` bucket under `public-days/`. Each file page lists its author and license:

- Door 1: [Field-of-fireflies-wilkes-ecology-preserve-photo-by-tyler-savitski.jpg](https://commons.wikimedia.org/wiki/File:Field-of-fireflies-wilkes-ecology-preserve-photo-by-tyler-savitski.jpg)
- Door 2: [Glowing Christmas Tree Lights in the Winter Night.jpg](https://commons.wikimedia.org/wiki/File:Glowing_Christmas_Tree_Lights_in_the_Winter_Night.jpg)
- Door 3: [Quokka sonriendo.jpg](https://commons.wikimedia.org/wiki/File:Quokka_sonriendo.jpg)
- Door 4: [Sun shining through trees.jpg](https://commons.wikimedia.org/wiki/File:Sun_shining_through_trees.jpg)
- Door 5: [Cape Byron Lighthouse at night.jpg](https://commons.wikimedia.org/wiki/File:Cape_Byron_Lighthouse_at_night.jpg)
- Door 6: [Pug in the snow.jpg](https://commons.wikimedia.org/wiki/File:Pug_in_the_snow.jpg)
- Door 7: [Sunrise breaking into the forest (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Sunrise_breaking_into_the_forest_%28Unsplash%29.jpg)
- Door 8: [Dandelion seed dispersal.jpg](https://commons.wikimedia.org/wiki/File:Dandelion_seed_dispersal.jpg)
- Door 9: [Bamboo Forest, Arashiyama, Kyoto, Japan.jpg](https://commons.wikimedia.org/wiki/File:Bamboo_Forest%2C_Arashiyama%2C_Kyoto%2C_Japan.jpg)
- Door 10: [Bokeh the lights of Christmas (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Bokeh_the_lights_of_Christmas_%28Unsplash%29.jpg)
- Door 11: [Christmas Tree Lights Bokeh.jpg](https://commons.wikimedia.org/wiki/File:Christmas_Tree_Lights_Bokeh.jpg)
- Door 12: [Capybara.jpg](https://commons.wikimedia.org/wiki/File:Capybara.jpg)
- Door 13: [Kintsugi.jpg](https://commons.wikimedia.org/wiki/File:Kintsugi.jpg)
- Door 14: [Sun rays through the forest trees.jpg](https://commons.wikimedia.org/wiki/File:Sun_rays_through_the_forest_trees.jpg)
- Door 15: [Aurora borealis over Lapland (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Aurora_borealis_over_Lapland_%28Unsplash%29.jpg)
- Door 16: [Christmas Lights Bokeh Effect (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Christmas_Lights_Bokeh_Effect_%28Unsplash%29.jpg)
- Door 17: [Winter Cabin - Wild River State Park, Minnesota (39126789754).jpg](https://commons.wikimedia.org/wiki/File:Winter_Cabin_-_Wild_River_State_Park%2C_Minnesota_%2839126789754%29.jpg)
- Door 18: [Aurora Borealis over Senja, Norway.jpg](https://commons.wikimedia.org/wiki/File:Aurora_Borealis_over_Senja%2C_Norway.jpg)
- Door 19: [Hot Chocolate (Unsplash).jpg](https://commons.wikimedia.org/wiki/File:Hot_Chocolate_%28Unsplash%29.jpg)
- Door 20: [Sea otters holding hands.jpg](https://commons.wikimedia.org/wiki/File:Sea_otters_holding_hands.jpg)
- Door 21: [Winter Morning Sunrise Tunnel View Yosemite Valley - Yosemite National Park (5763418254).jpg](https://commons.wikimedia.org/wiki/File:Winter_Morning_Sunrise_Tunnel_View_Yosemite_Valley_-_Yosemite_National_Park_%285763418254%29.jpg)
- Door 22: [Warm lights.jpg](https://commons.wikimedia.org/wiki/File:Warm_lights.jpg)
- Door 23: [Kitten in Slipper.jpg](https://commons.wikimedia.org/wiki/File:Kitten_in_Slipper.jpg)
- Door 24: [Snowclad houses in the night.jpg](https://commons.wikimedia.org/wiki/File:Snowclad_houses_in_the_night.jpg)
