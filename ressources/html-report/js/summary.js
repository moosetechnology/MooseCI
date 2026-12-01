// Top of the page: header meta and measures.
(function (R) {
  'use strict';

  function renderMeta(report) {
    var parts = [];
    if (report.project) {
      parts.push(report.project);
    }
    if (report.generatedAt) {
      parts.push(new Date(report.generatedAt).toLocaleString());
    }
    document.getElementById('meta').textContent = parts.length ? parts.join(' · ') : 'Analysis report';
  }

  function measure(label, value) {
    var cell = R.el('div', 'measure');
    cell.appendChild(R.el('dt', null, label));
    cell.appendChild(R.el('dd', null, value));
    return cell;
  }

  function issuesMeasure() {
    var counts = R.countBySeverity();
    var total = R.SEVERITIES.reduce(function (sum, severity) {
      return sum + counts[severity];
    }, 0);

    var cell = measure('Issues', total);
    cell.classList.add('measure-issues');

    if (total > 0) {
      cell.appendChild(severityBar(counts));
    }

    var breakdown = R.el('div', 'measure-breakdown');
    R.SEVERITIES.forEach(function (severity) {
      var tag = R.severityTag(severity);
      tag.textContent = String(counts[severity]);
      tag.title = severity;
      breakdown.appendChild(tag);
    });
    cell.appendChild(breakdown);
    cell.appendChild(categorySplit());
    return cell;
  }

  // One segment per severity, as wide as its share of the issues.
  function severityBar(counts) {
    var bar = R.el('div', 'severity-bar');
    R.SEVERITIES.forEach(function (severity) {
      if (!counts[severity]) {
        return;
      }
      var segment = R.el('span', 'severity-bar-segment severity-' + severity.toLowerCase());
      segment.style.flexGrow = String(counts[severity]);
      segment.title = R.plural(counts[severity], severity.toLowerCase() + ' issue');
      bar.appendChild(segment);
    });
    return bar;
  }

  // The issues of each category, e.g. "Architecture constraints 0" and "Quality rules 1033".
  function categorySplit() {
    var split = R.el('div', 'measure-split');
    R.CATEGORIES.forEach(function (category) {
      var count = R.totalIssues(R.groupsIn(category.key));
      var row = R.el('div', 'measure-split-row' + (count === 0 ? ' is-zero' : ''));
      row.appendChild(R.el('span', 'measure-split-label', category.title));
      row.appendChild(R.el('span', 'measure-split-count', count));
      split.appendChild(row);
    });
    return split;
  }

  // Lines of code in thousands from 1000, like the console (MCIPyLinesOfCodeMetric class >> formatValue:):
  // 22893 -> 22.9k, 1049 -> 1k. The exact value stays in the title.
  function metricMeasure(key, value) {
    if (key !== 'loc' || typeof value !== 'number' || value < 1000) {
      return measure(R.humanize(key), value);
    }
    var tenths = Math.round(value / 100);
    var cell = measure(R.humanize(key), (tenths % 10 === 0 ? String(tenths / 10) : (tenths / 10).toFixed(1)) + 'k');
    cell.title = value + ' lines';
    return cell;
  }

  function renderMeasures(report) {
    var measures = document.getElementById('measures');
    var metrics = report.metrics || {};
    R.clear(measures);

    Object.keys(metrics).forEach(function (key) {
      measures.appendChild(metricMeasure(key, metrics[key]));
    });
    measures.appendChild(issuesMeasure());
  }

  R.renderSummary = function () {
    var report = R.state.report;
    renderMeta(report);
    renderMeasures(report);
  };
})(window.MooseCIReport = window.MooseCIReport || {});
