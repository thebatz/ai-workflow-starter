export default function HomePage() {
  return (
    <main className="container py-24">
      <h1 className="text-4xl font-bold tracking-tight">
        {"{{PROJECT_NAME}}"}
      </h1>
      <p className="mt-4 max-w-prose text-muted-foreground">
        {"{{PROJECT_DESCRIPTION}}"}
      </p>

      <p className="mt-12 max-w-prose text-sm text-muted-foreground">
        Edit <code className="rounded bg-muted px-1 py-0.5">app/page.tsx</code>{" "}
        to get started. Add a CMS, auth, or any other brick when you need it —
        see{" "}
        <code className="rounded bg-muted px-1 py-0.5">
          .cursor/skills/
        </code>{" "}
        for available procedures.
      </p>
    </main>
  );
}
