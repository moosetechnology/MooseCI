// Development only: sample data used when the report slot in index.html is empty.
// The generated report does not include this file.
window.MooseCIReport = window.MooseCIReport || {};
window.MooseCIReport.sampleReport = {
  "metrics": {
    "packages": 4,
    "classes": 23
  },
  "violations": [
    {
      "rule": "domain cannot dependOn infra",
      "category": "architecture",
      "severity": "Error",
      "count": 3,
      "entities": [
        {
          "entity": "bootstrap -> Repository",
          "file": "domain/DomainBootstrap.java",
          "startLine": 8,
          "endLine": 14
        },
        {
          "entity": "Order -> Repository",
          "file": "domain/Order.java",
          "startLine": 21,
          "endLine": 27
        },
        {
          "entity": "total -> query",
          "file": "domain/Order.java",
          "startLine": 33,
          "endLine": 40
        }
      ]
    },
    {
      "rule": "ui canOnly dependOn domain",
      "category": "architecture",
      "severity": "Error",
      "count": 1,
      "entities": [
        {
          "entity": "get -> load",
          "file": "ui/Controller.java",
          "startLine": 10,
          "endLine": 12
        }
      ]
    },
    {
      "rule": "Large class",
      "category": "quality",
      "severity": "Warning",
      "count": 2,
      "entities": [
        {
          "entity": "OrderService",
          "file": "domain/OrderService.java",
          "startLine": 1,
          "endLine": 412
        },
        {
          "entity": "LegacyMapper",
          "file": "infra/LegacyMapper.java",
          "startLine": 1,
          "endLine": 298
        }
      ]
    },
    {
      "rule": "Too many parameters",
      "category": "quality",
      "severity": "Warning",
      "count": 1,
      "entities": [
        {
          "entity": "createOrder",
          "file": "domain/OrderService.java",
          "startLine": 54,
          "endLine": 81
        }
      ]
    },
    {
      "rule": "Unused parameter",
      "category": "quality",
      "severity": "Information",
      "count": 4,
      "entities": [
        {
          "entity": "id",
          "file": "ui/Controller.java",
          "startLine": 10,
          "endLine": 10
        },
        {
          "entity": "context",
          "file": "infra/Repository.java",
          "startLine": 18,
          "endLine": 18
        },
        {
          "entity": "locale",
          "file": "ui/View.java",
          "startLine": 42,
          "endLine": 42
        },
        {
          "entity": "</script><b>escaped</b>",
          "file": "ui/View.java",
          "startLine": 57,
          "endLine": 57
        }
      ]
    },
    {
      "rule": "Unused local variable",
      "category": "quality",
      "severity": "Hint",
      "count": 2,
      "entities": [
        {
          "entity": "tmp",
          "file": "infra/LegacyMapper.java",
          "startLine": 120,
          "endLine": 120
        },
        {
          "entity": "result",
          "file": "domain/OrderService.java",
          "startLine": 233,
          "endLine": 233
        }
      ]
    },
    {
      "rule": "Shadowed attribute",
      "category": "quality",
      "severity": "Hint",
      "count": 1,
      "entities": [
        {
          "entity": "Order",
          "file": null,
          "startLine": null,
          "endLine": null
        }
      ]
    }
  ],
  "visualizations": [
    {
      "title": "DSM of packages",
      "file": "visualizations/1-dsm-packages.svg",
      "svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"240\" height=\"160\" viewBox=\"0 0 240 160\"><rect width=\"240\" height=\"160\" fill=\"#1f2433\"/><g font-family=\"sans-serif\" font-size=\"11\" fill=\"#fff\"><text x=\"10\" y=\"70\">ui</text><text x=\"10\" y=\"100\">domain</text><text x=\"10\" y=\"130\">infra</text></g><g stroke=\"#555\"><rect x=\"70\" y=\"55\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"100\" y=\"55\" width=\"30\" height=\"30\" fill=\"#f0736a\"/><rect x=\"130\" y=\"55\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"70\" y=\"85\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"100\" y=\"85\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"130\" y=\"85\" width=\"30\" height=\"30\" fill=\"#6ea8eb\"/><rect x=\"70\" y=\"115\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"100\" y=\"115\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/><rect x=\"130\" y=\"115\" width=\"30\" height=\"30\" fill=\"#2e3a55\"/></g></svg>"
    },
    {
      "title": "Architectural map of packages in example\\..+",
      "file": "visualizations/2-architecturalMap-packages.svg",
      "svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"140\" viewBox=\"0 0 300 140\"><rect width=\"300\" height=\"140\" fill=\"#1f2433\"/><g fill=\"#2e3a55\" stroke=\"#fff\" stroke-dasharray=\"6 4\"><rect x=\"120\" y=\"10\" width=\"60\" height=\"30\"/><rect x=\"30\" y=\"95\" width=\"90\" height=\"30\"/><rect x=\"180\" y=\"95\" width=\"80\" height=\"30\"/></g><g stroke=\"#fff\"><line x1=\"140\" y1=\"40\" x2=\"80\" y2=\"95\"/><line x1=\"160\" y1=\"40\" x2=\"220\" y2=\"95\"/></g><g font-family=\"sans-serif\" font-size=\"14\" fill=\"#fff\"><text x=\"140\" y=\"30\">ui</text><text x=\"50\" y=\"115\">domain</text><text x=\"205\" y=\"115\">infra</text></g></svg>"
    }
  ]
};
