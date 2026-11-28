import Link from "next/link";

export default function Home() {
  return (
    <>
      <h2>Welcome to the City Stand Bus Office</h2>
      <Link href="/routes">See the routes</Link>
    </>
  );
}
