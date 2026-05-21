const PROJECT_NAME = "{{PROJECT_NAME}}";
const PROJECT_DESCRIPTION = "{{PROJECT_DESCRIPTION}}";

export default function HomePage() {
  return (
    <main className="container py-24">
      <h1 className="text-4xl font-bold tracking-tight">{PROJECT_NAME}</h1>
      <p className="text-muted-foreground mt-4 max-w-prose">
        {PROJECT_DESCRIPTION}
      </p>

      <p className="text-muted-foreground mt-12 max-w-prose text-sm">
        Edit <code className="bg-muted rounded px-1 py-0.5">app/page.tsx</code>{" "}
        to get started. Add a CMS, auth, or any other brick when you need it —
        see{" "}
        <code className="bg-muted rounded px-1 py-0.5">.cursor/skills/</code>{" "}
        for available procedures.
      </p>
    </main>
  );
}
