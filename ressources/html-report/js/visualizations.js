// Visualizations exported by MooseCI (DSM, architectural map...), shown between the summary and the issues.
// The SVG is displayed through an <img>, so nothing in it runs or styles the page.
(function (R) {
  'use strict';

  function svgUrl(svg) {
    return URL.createObjectURL(new Blob([svg], { type: 'image/svg+xml' }));
  }

  function renderVisualization(visualization) {
    var url = svgUrl(visualization.svg);
    var figure = R.el('figure', 'visualization');

    var caption = R.el('figcaption', 'visualization-caption');
    caption.appendChild(R.el('span', 'visualization-title', visualization.title));
    var open = R.el('a', 'visualization-open', 'Open full size');
    open.href = url;
    open.target = '_blank';
    open.rel = 'noopener';
    caption.appendChild(open);
    figure.appendChild(caption);

    var image = R.el('img', 'visualization-image');
    image.src = url;
    image.alt = visualization.title;
    figure.appendChild(image);
    return figure;
  }

  R.renderVisualizations = function () {
    var visualizations = (R.state.report.visualizations || []).filter(function (visualization) {
      return visualization.svg;
    });
    var section = document.getElementById('visualizations');
    var list = document.getElementById('visualization-list');
    R.clear(list);
    section.hidden = visualizations.length === 0;
    visualizations.forEach(function (visualization) {
      list.appendChild(renderVisualization(visualization));
    });
  };
})(window.MooseCIReport = window.MooseCIReport || {});
