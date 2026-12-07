# The Lantern Tower advent calendar

Open `index.html` in Chrome, Edge, Safari or Firefox. It needs an internet connection, because the 3D library loads from the web.

It opens on a floating winter island with the tower on it, and two buttons below:

## 1. View the calendar (for everyone)

This shows the 24 days you write in `days.js`.

- Edit `days.js` in any text editor (Notepad works). Each door has:
  - `kind`: `"Letter"`, `"Gift"` or `"Photo"`. This sets what sits in the room: a letter, a gift box, or a covered picture.
  - `title` and `message`: the words on the card.
  - `photo` (optional): put the picture in `photos/` and write `"photos/your-picture.jpg"`.
- `to` and `from` at the top of `days.js` set the names on the plaque.
- Doors open on their own date in December. To check every door early, add `#preview` to the end of the address, for example `index.html#preview`.

## 2. Create your own

People write a letter, a gift or a photo for each door. Their work is kept in their browser, so they can carry on later. When they're done, there are two ways to send it:

- **Download gift file**: saves one `.html` file with their words and photos inside. They send it by email, WhatsApp or Drive, and the other person opens it in a browser. This works straight away, with nothing to set up.
- **Get share link**: makes a link that carries their words (photos are too big for links). The link only works for other people once the site is online.

## Putting it online (free)

Upload this folder to Netlify Drop (drag the folder onto app.netlify.com/drop), GitHub Pages or Vercel. After that, anyone can open the site and share links work.

"Back to the start" in the menu flies you back out to the island.

Photos inside the 3D rooms only show once the site is online, or when it runs from a local server. When the page is opened straight from your computer, the browser blocks pictures in 3D, but photos on the letter cards still show.
