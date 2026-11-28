import "./globals.css";

export const metadata = { title: "City Stand Bus Office" };

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        <header>City Stand Bus Office</header>
        <main>{children}</main>
        <footer>Roll number: 247239</footer>
      </body>
    </html>
  );
}
