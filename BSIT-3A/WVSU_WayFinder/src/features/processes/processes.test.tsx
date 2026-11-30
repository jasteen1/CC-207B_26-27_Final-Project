import { screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { renderApp } from "../../test-utils";
import { progressStore } from "../../lib/progress";

beforeEach(() => progressStore._reset());

describe("Student Processes (demo fixtures)", () => {
  it("searchable list", async () => {
    renderApp("/processes");
    expect(await screen.findByText("Demo Enrollment")).toBeInTheDocument();
    await userEvent.type(screen.getByRole("searchbox"), "clearance{Enter}");
    expect(await screen.findByText("Demo Clearance")).toBeInTheDocument();
    expect(screen.queryByText("Demo Enrollment")).not.toBeInTheDocument();
  });

  it("filters by inferred category and shows summaries and data status", async () => {
    renderApp("/processes");
    const enrollment = await screen.findByRole("link", { name: /Demo Enrollment/ });
    expect(within(enrollment).getByText("Complete your enrollment for the current term (demo procedure).")).toBeInTheDocument();
    expect(within(enrollment).getByText("Demo", { exact: true })).toBeInTheDocument();

    await userEvent.click(screen.getByRole("button", { name: "Academic services (2)" }));
    expect(screen.getByText("Showing 2 guides")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Demo Transcript of Records/ })).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /Demo Clearance/ })).not.toBeInTheDocument();
  });

  it("clears the search and restores all categories", async () => {
    renderApp("/processes");
    await screen.findByText("Demo Enrollment");
    await userEvent.type(screen.getByRole("searchbox"), "clearance{Enter}");
    expect(await screen.findByText("Demo Clearance")).toBeInTheDocument();

    await userEvent.click(screen.getByRole("button", { name: "Clear search" }));
    expect(await screen.findByText("Demo Enrollment")).toBeInTheDocument();
    expect(screen.getByText("Showing 3 guides")).toBeInTheDocument();
  });

  it("shows matching guide suggestions while typing", async () => {
    renderApp("/processes");
    const search = screen.getByRole("searchbox");
    await userEvent.type(search, "clear");
    const suggestions = await screen.findByRole("region", { name: "Matching process guides" });
    expect(await within(suggestions).findByRole("link", { name: /Demo Clearance/ })).toHaveAttribute(
      "href",
      "/processes/proc-demo-clearance",
    );
    expect(screen.queryByText("No guide matches “clear”")).not.toBeInTheDocument();
  });

  it("detail: before you start, documents, ordered steps, saved progress, show office on map", async () => {
    renderApp("/processes/proc-demo-enrollment");
    expect(await screen.findByText("Before you start")).toBeInTheDocument();
    expect(screen.getByText("Assessment form")).toBeInTheDocument();
    expect(screen.getByText(/0 of 3/)).toBeInTheDocument();
    const bar = screen.getByRole("region", { name: "Next step" });
    expect(within(bar).getByRole("link", { name: "Take me there" })).toHaveAttribute("href", "/map?to=office-demo-registrar");
    await userEvent.click(within(bar).getByRole("button", { name: /mark step complete/i }));
    expect(screen.getByText(/1 of 3/)).toBeInTheDocument();
    expect(within(screen.getByRole("region", { name: "Next step" })).getByText("Cashier")).toBeInTheDocument();
    expect(JSON.parse(localStorage.getItem("wf.process.progress.v1")!)).toEqual({ "proc-demo-enrollment": [1] });
  });

  it("unknown guide → clear empty state", async () => {
    renderApp("/processes/nope");
    expect(await screen.findByText("Guide not available")).toBeInTheDocument();
  });
});
