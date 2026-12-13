# Design findings

**1. Preload images and icons so they don't pop in**

Flutter loads images and icons into memory when a widget first asks for them, and decoding takes time. So they are painted a few frames late. Precache them during splash view so they are ready when painted.

Link: https://flutterpro.design/details/md/precache-icons

**2. Show scrollbars on vertical scrollables**

A scrollbar shows the user where they are in the list and how much is left.

Link: https://flutterpro.design/details/md/scrollbars

**3. Keep statusbar tap scrolling to top on iOS**

Tapping the statusbar scrolls the page to the top; it's native to iOS and users expect it. It works out of the box, but a custom `ScrollController` silently breaks it.

Link: https://flutterpro.design/details/md/statusbar-tap-scroll

**4. Limit text scaling so layouts don't break**

Some users increase their device's text size for accessibility, and at high scales layouts overflow and break. After the fix, run the app at the capped scale yourself to confirm nothing breaks.

Link: https://flutterpro.design/details/md/text-scale-factor

**5. Show a friendly view when a widget breaks**

When a widget fails to build, users see an empty grey box in release. Show a friendly "Something went wrong" in the app's own colors instead.

Link: https://flutterpro.design/details/md/friendly-error-view
