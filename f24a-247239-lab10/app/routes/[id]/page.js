import Link from "next/link";
import { notFound } from "next/navigation";
import { routes } from "../../routes";

export default async function Route({ params }) {
  const { id } = await params;
  const route = routes.find((r) => r.id === Number(id));
  if (!route) {
    notFound();
  }
  return (
    <>
      <h2>
        {route.city}, {route.time}, {route.price}
      </h2>
      <Link href="/routes">Back</Link>
    </>
  );
}
