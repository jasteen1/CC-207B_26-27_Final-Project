import { useEffect, useState, type FormEvent } from "react";
import { Link, useNavigate, useSearchParams } from "react-router-dom";
import { DocIcon, SearchIcon } from "../../components/Icons";
import LoadError from "../../components/LoadError";
import Notice from "../../components/Notice";
import { DataBadge } from "../../components/PlaceCard";
import { listProcesses } from "../../lib/data";
import { useAsync } from "../../lib/usePlaces";

const PROCESS_CATEGORIES = [
  "Academic services",
  "Scholarships & aid",
  "Permits & activities",
  "Housing",
  "Student services",
] as const;

function getProcessCategory(name: string): (typeof PROCESS_CATEGORIES)[number] {
  const normalized = name.toLowerCase();
  if (/scholarship|subsidy|grant|financial|aid/.test(normalized)) return "Scholarships & aid";
  if (/permit|activity|organization/.test(normalized)) return "Permits & activities";
  if (/dormitory|housing|residence/.test(normalized)) return "Housing";
  if (/academic|enrollment|subject|grade|absence|leave|transcript/.test(normalized)) return "Academic services";
  return "Student services";
}

export default function ProcessListPage() {
  const [params] = useSearchParams();
  const q = params.get("q") ?? "";
  const [value, setValue] = useState(q);
  const [activeCategory, setActiveCategory] = useState<string>("All");
  const [suggestionsOpen, setSuggestionsOpen] = useState(false);
  const [suggestionQuery, setSuggestionQuery] = useState("");
  const navigate = useNavigate();
  const res = useAsync(`proc:${q}`, () => listProcesses(q));
  const activeSuggestionQuery = suggestionsOpen && suggestionQuery === value.trim() ? suggestionQuery : "";
  const sortedProcesses = res.state === "done"
    ? [...res.result.data].sort((a, b) => a.name.localeCompare(b.name))
    : [];
  const availableCategories = PROCESS_CATEGORIES.filter((category) =>
    sortedProcesses.some((process) => getProcessCategory(process.name) === category),
  );
  const visibleProcesses = activeCategory === "All"
    ? sortedProcesses
    : sortedProcesses.filter((process) => getProcessCategory(process.name) === activeCategory);

  useEffect(() => {
    const query = value.trim();
    if (!suggestionsOpen || !query) {
      setSuggestionQuery("");
      return;
    }

    const timeout = window.setTimeout(() => setSuggestionQuery(query), 200);
    return () => window.clearTimeout(timeout);
  }, [value, suggestionsOpen]);

  function submit(e: FormEvent) {
    e.preventDefault();
    setSuggestionsOpen(false);
    setActiveCategory("All");
    navigate(value.trim() ? `/processes?q=${encodeURIComponent(value.trim())}` : "/processes");
  }

  function clearSearch() {
    setValue("");
    setSuggestionsOpen(false);
    setActiveCategory("All");
    navigate("/processes");
  }

  return (
    <section>
      <h1 className="page-title">What do you need to process?</h1>
      <p className="muted">Clear steps for common student transactions.</p>
      <div className="process-search-wrap">
        <form className="searchbar" role="search" onSubmit={submit}>
          <SearchIcon />
          <input
            type="search"
            value={value}
            onChange={(e) => { setValue(e.target.value); setSuggestionsOpen(true); }}
            onFocus={() => setSuggestionsOpen(true)}
            onKeyDown={(e) => { if (e.key === "Escape") setSuggestionsOpen(false); }}
            placeholder="Search student processes"
            aria-label="Search student processes"
            aria-expanded={Boolean(activeSuggestionQuery)}
            aria-controls={activeSuggestionQuery ? "process-suggestions" : undefined}
          />
          {value && <button className="process-search-clear" type="button" onClick={clearSearch} aria-label="Clear search">Clear</button>}
        </form>
        {activeSuggestionQuery && <ProcessSuggestions query={activeSuggestionQuery} />}
      </div>
      {res.state === "loading" && <p className="muted" role="status">Loading…</p>}
      {res.state === "error" && <LoadError what="process guides" onRetry={res.reload} />}
      {res.state === "done" && (
        <>
          {res.result.notice && <Notice>{res.result.notice}</Notice>}
          {res.result.data.length === 0 && (
            <div className="card empty" role="status">
              <h2>{q ? `No guide matches “${q}”` : "No process guides published yet"}</h2>
              <p className="muted">Only guides verified by the university are shown. Ask the office directly, or try <Link className="inline-link" to="/directory">the Directory</Link>.</p>
            </div>
          )}
          {sortedProcesses.length > 0 && (
            <>
              <p className="process-result-count" role="status">
                Showing {visibleProcesses.length} {visibleProcesses.length === 1 ? "guide" : "guides"}
              </p>
              <div className="chips process-categories" aria-label="Filter process guides">
                <button
                  type="button"
                  className={`chip${activeCategory === "All" ? " on" : ""}`}
                  aria-pressed={activeCategory === "All"}
                  onClick={() => setActiveCategory("All")}
                >
                  All ({sortedProcesses.length})
                </button>
                {availableCategories.map((category) => {
                  const count = sortedProcesses.filter((process) => getProcessCategory(process.name) === category).length;
                  return (
                    <button
                      key={category}
                      type="button"
                      className={`chip${activeCategory === category ? " on" : ""}`}
                      aria-pressed={activeCategory === category}
                      onClick={() => setActiveCategory(category)}
                    >
                      {category} ({count})
                    </button>
                  );
                })}
              </div>
              {visibleProcesses.length > 0 ? (
                <div className="list-grid">
                  {visibleProcesses.map((p) => (
                    <Link key={p.id} to={`/processes/${p.id}`} className="card proc-row">
                      <span className="proc-icon"><DocIcon /></span>
                      <span className="proc-text">
                        <strong className="place-name">{p.name}</strong>
                        {p.summary && <span className="muted small proc-summary">{p.summary}</span>}
                        <span className="proc-meta">
                          <span className="muted small">{p.steps.length} {p.steps.length === 1 ? "step" : "steps"}</span>
                          <DataBadge status={p.isDemo ? "demo" : "verified"} />
                        </span>
                      </span>
                      <span className="proc-arrow" aria-hidden>›</span>
                    </Link>
                  ))}
                </div>
              ) : (
                <div className="card empty" role="status">
                  <h2>No {activeCategory.toLowerCase()} guides match your search</h2>
                  <button className="link-btn" type="button" onClick={() => setActiveCategory("All")}>Show all guides</button>
                </div>
              )}
            </>
          )}
        </>
      )}
    </section>
  );
}

function ProcessSuggestions({ query }: { query: string }) {
  const res = useAsync(`process-suggestions:${query}`, () => listProcesses(query));

  return (
    <div className="process-suggestions" id="process-suggestions" role="region" aria-label="Matching process guides">
      {res.state === "loading" && <p className="process-suggestions-status" role="status">Finding matching guides…</p>}
      {res.state === "error" && <LoadError what="process suggestions" onRetry={res.reload} />}
      {res.state === "done" && (
        <>
          {res.result.notice && <Notice>{res.result.notice}</Notice>}
          {res.result.data.length > 0 ? (
            <ul className="process-suggestion-list">
              {res.result.data.slice(0, 5).map((process) => (
                <li key={process.id}>
                  <Link className="process-suggestion" to={`/processes/${process.id}`}>
                    <span className="process-suggestion-text">
                      <strong>{process.name}</strong>
                      <span className="muted small">{process.summary || `${process.steps.length} steps`}</span>
                    </span>
                    <span className="process-suggestion-arrow" aria-hidden="true">›</span>
                  </Link>
                </li>
              ))}
            </ul>
          ) : (
            <p className="process-suggestions-status">No matching process guides.</p>
          )}
        </>
      )}
    </div>
  );
}
