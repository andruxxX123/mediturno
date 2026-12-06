export function makeSite(template, revision) {
  if (!/^(local|[a-f0-9]{7,40})$/.test(revision)) {
    throw new Error("La versión debe ser local o un SHA hexadecimal.");
  }
  if (!template.includes("{{VERSION}}")) {
    throw new Error("Falta la versión en la plantilla.");
  }
  return {
    html: template.replaceAll("{{VERSION}}", revision),
    health: JSON.stringify({ status: "ok", version: revision }) + "\n"
  };
}

