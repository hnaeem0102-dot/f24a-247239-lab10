import Link from "next/link";
import { routes } from "../routes";

export default function Routes() {
  return (
    <>
      <h2>Today's buses</h2>
      <ul>
        {routes.map((r) => (
          <li key={r.id}>
            <Link href={`/routes/${r.id}`}>
              {r.city}, {r.time}, {r.price}
            </Link>
          </li>
        ))}
      </ul>
    </>
  );
}
