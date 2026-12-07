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
| Letter | A tall paper letter that opens by itself. Long letters split into pages, with Next and Back. |
| Gift | A gift box. Tap it, a fortune cookie floats out, tap again to break it and read the fortune slip. |
| Photo | A framed picture with a caption. |
| Video | A video that plays when you press play (YouTube link, video link or uploaded file). |

Rooms come in five styles: Hearth, Log cabin, Nordic, Library and Candy.

## Filling in your own days

Edit `days.js` in any text editor. The notes at the top explain each field: `kind`, `title`, `message`, `photo`, `link` and `room`. `to` and `from` set the names on the plaque.

## Making one for someone

In "Make one for someone", pick a door, choose what waits inside and a room style, and save. Work is kept in the browser, so you can carry on later. When you're done:

- **Download gift file** saves one `.html` file with the words, photos and video files inside. Send it by email or chat and it opens in any browser.
- **Get share link** makes a link that carries the words and video links (photos and video files are too big for a link). Share links work for other people once the site is online.

## Putting it online (free)

Upload this folder to Netlify Drop, GitHub Pages or Vercel. Photos inside the 3D rooms only show when the site is online or served from a local server; opened straight from your computer, the browser blocks pictures in 3D.
