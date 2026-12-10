// src/shared/ui/components/charts/charts.test.js
//
// Smoke test dos wrappers: validam a fiação (merge de options, injeção de
// height, guarda de ResizeObserver) sem depender do motor SVG do Carbon,
// que o jsdom não implementa.
import { render, screen } from "@testing-library/svelte";
import { describe, it, expect, vi } from "vitest";
import RadarChart from "./RadarChart.svelte";
import LineChart from "./LineChart.svelte";
import BarChartGrouped from "./BarChartGrouped.svelte";
import DonutChart from "./DonutChart.svelte";
import ScatterChart from "./ScatterChart.svelte";
import { comLocale } from "./localeCarbon.js";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (
    await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")
  ).default;
  return {
    RadarChart: stub,
    BarChartGrouped: stub,
    DonutChart: stub,
    LineChart: stub,
    ScatterChart: stub,
  };
});

const DATA = [{ group: "A", stage: "Infantil", value: 10 }];

describe("wrappers de gráfico (Carbon)", () => {
  it.each([
    ["RadarChart", RadarChart],
    ["LineChart", LineChart],
    ["BarChartGrouped", BarChartGrouped],
    ["DonutChart", DonutChart],
    ["ScatterChart", ScatterChart],
  ])("%s renderiza título e injeta height nas options", (name, Component) => {
    render(Component, {
      props: { data: DATA, options: { title: `Título ${name}` } },
    });

    expect(screen.getByText(new RegExp(`Título ${name}`))).toBeInTheDocument();
    const stub = document.querySelector('[data-testid="carbon-chart-stub"]');
    expect(stub).toBeInTheDocument();
    // height padrão do wrapper (320px) injetado nas options
    expect(stub).toHaveAttribute("data-height", "320");
  });

  it.each([
    ["RadarChart", RadarChart],
    ["LineChart", LineChart],
    ["BarChartGrouped", BarChartGrouped],
    ["DonutChart", DonutChart],
    ["ScatterChart", ScatterChart],
  ])("%s passa o menu do Carbon em PT-BR (#431)", (name, Component) => {
    render(Component, { props: { data: DATA, options: { title: name } } });
    const stub = document.querySelector('[data-testid="carbon-chart-stub"]');
    expect(stub).toHaveAttribute("data-export-csv", "Exportar CSV");
  });

  it("comLocale preserva a tradução própria da tela", () => {
    const o = comLocale({ title: "x", locale: { translations: { toolbar: { exportAsCSV: "CSV!" } } } });
    expect(o.title).toBe("x");
    expect(o.locale.translations.toolbar.exportAsCSV).toBe("CSV!");
    expect(o.locale.translations.toolbar.showAsTable).toBe("Ver como tabela");
  });

  it("aceita height customizado", () => {
    render(RadarChart, {
      props: {
        data: DATA,
        height: "440px",
        options: { title: "Altura custom" },
      },
    });
    const stub = document.querySelector('[data-testid="carbon-chart-stub"]');
    expect(stub).toHaveAttribute("data-height", "440");
  });

  it("propaga data para o chart", () => {
    render(LineChart, { props: { data: DATA, options: {} } });
    const stub = document.querySelector('[data-testid="carbon-chart-stub"]');
    expect(stub).toHaveAttribute("data-rows", String(DATA.length));
  });

  describe("RadarChart: guarda de unhandledrejection (issue #200)", () => {
    function dispatchRejection(reason) {
      const event = new Event("unhandledrejection", { cancelable: true });
      Object.defineProperty(event, "reason", { value: reason });
      window.dispatchEvent(event);
      return event;
    }

    it("suprime rejeições com reason string (datum do eixo do Carbon)", () => {
      const { unmount } = render(RadarChart, {
        props: { data: DATA, options: { title: "Radar guard" } },
      });

      const event = dispatchRejection("Infantil");
      expect(event.defaultPrevented).toBe(true);

      unmount();
    });

    it("propaga rejeições com reason Error (erros reais)", () => {
      const { unmount } = render(RadarChart, {
        props: { data: DATA, options: { title: "Radar guard" } },
      });

      const boom = new Error("prova real");
      const event = dispatchRejection(boom);
      expect(event.defaultPrevented).toBe(false);

      unmount();
    });

    it("desmonta o listener ao destruir o componente", () => {
      const { unmount } = render(RadarChart, {
        props: { data: DATA, options: { title: "Radar guard" } },
      });
      unmount();

      const event = dispatchRejection("Infantil");
      expect(event.defaultPrevented).toBe(false);
    });
  });
});