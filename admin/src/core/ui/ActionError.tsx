export function ActionError({ error }: { error: Error | null }) {
  return (
    error && (
      <p className="error" role="alert">
        {error.message}
      </p>
    )
  );
}
