# Configuration

Moose-CI uses a `moose-ci.ston` config file. Run `moose-ci init` to create one.

## Report output

Running `analyze` prints the report to the console and writes it to files in the output directory (`.moose-ci/report/` by default, relative to the analyzed project).

By default a JSON report is written to `report-<TIMESTAMP>.json`:

```json
{
  "metrics" : {
    "files" : 8,
    "loc" : 5,
    "packages" : 2,
    "classes" : 3
  },
  "violations" : [
    {
      "rule" : "No docstring",
      "category" : "quality",
      "severity" : "Hint",
      "count" : 3,
      "entities" : [
        {
          "entity" : "DummyClass",
          "file" : "relative/path/to/no_docstring.py",
          "startLine" : 1,
          "endLine" : 2
        }
      ]
    }
  ]
}
```

Only rules with at least one violation are listed. Violations are grouped by rule. Each group contains the rule name, its category (`quality`, or `architecture` for [architecture constraints](rules.md?id=architecture-constraints)), its severity, the number of violating entities and the details of each entity (name, file and source lines). For architecture rules, the entity is a dependency written `source -> target`.

You can configure the output in `moose-ci.ston`:

```ston
#outputFormats : [
		#json,
		#html
],
#outputPath : '.moose-ci/report'
```

- `#outputFormats`: list of formats to write: `#json` and `#html`. The HTML report (`report-<TIMESTAMP>.html`) is a single self-contained file that opens in any browser, with filters by severity and rule, and architecture constraints listed apart from quality rules.
- `#outputPath`: directory (relative to the project) where the report files are written.

After the report, `analyze` lists every file it wrote, relative to the project:

```
Generating visualizations...
Generating report...
Files
    .moose-ci/report/report-<TIMESTAMP>.json
    .moose-ci/report/report-<TIMESTAMP>.html
    .moose-ci/report/visualizations/1-dsm-packages.svg
```

`Generating visualizations...` is only printed when the config has [visualizations](#visualizations). They are generated first, so that the reports can include them.

## Rules

See the [available rules](rules.md).

You can update the rules list and customize each rule's thresholds:

```ston
...
#rules : [
		#long_file: { #loc: 1000 },
		#no_docstring,
		#too_many_parameters: { #parameters: 10 }
]
...
```

A rule that defines thresholds must use the dictionary form and must provide every one of its threshold keys. A missing key is reported as a validation error; a bare symbol is only valid for rules without thresholds.

To check dependencies between modules, add the `#architecture` rule. See [Architecture constraints](rules.md?id=architecture-constraints).

## Metrics

See the [available metrics](metrics.md).

You can also choose which metrics to compute:

```ston
...
#metrics : [
		#files,
		#loc,
		#packages,
		#classes
]
...
```

Metrics can be omitted (or set to an empty list) if you do not want to compute any metric.

## Ignoring files

To stop reporting issues in some files, such as generated code or tests, list them in `#ignore`, with patterns similar to a `.gitignore`:

```ston
...
#ignore : [
		'generated/**',
		'**/test/**',
		'*Test.java'
]
...
```

Patterns are matched against the path of each issue's file, relative to the analyzed project folder:

- `*` matches any characters except `/`: `*Test.java`;
- `**` matches any characters, `/` included: `generated/**` is everything under `generated/`, and `**/test/**` is any `test` folder, at any depth;
- `?` matches one character except `/`;
- a pattern without `/` matches the file name in any folder: `*Test.java` matches `FooTest.java` and `a/b/FooTest.java`.

Ignored files are still analyzed: they stay in the model, so the types they define are still known when analyzing the other files. Only their issues are hidden from the reports. The metrics still count them.

`#ignore` must be a list of strings; any other value stops `analyze` with an error.

## VerveineJ options

Java projects are parsed by [VerveineJ](https://github.com/moosetechnology/VerveineJ). `#verveineJ` passes it some of its command-line options:

```ston
...
#verveineJ : {
		#alllocals : true,
		#autocp : 'lib',
		#cp : [ 'libs/a.jar', 'classes' ],
		#excludepath : [ '*/generated/*' ]
}
...
```

| Option | VerveineJ flag | Value | Default |
|---|---|---|---|
| `#alllocals` | `-alllocals` | `true` or `false`: also output local variables of primitive types | `true` |
| `#autocp` | `-autocp <folder>` | a folder: every jar under it is added to the classpath | none |
| `#cp` | `-cp <a>:<b>` | a list of jars or class folders for the classpath | none |
| `#excludepath` | `-excludepath <glob>` (once per pattern) | a list of patterns of files not to parse | none |

Every option is optional, and so is `#verveineJ`: without it, VerveineJ runs with `-alllocals` only.

- Paths of `#autocp` and `#cp` are relative to the analyzed project folder (absolute paths are kept).
- `#excludepath` patterns are VerveineJ's: they are matched against the absolute path of each file, `*` matches any characters, and a pattern that starts with neither `/` nor `*` matches anywhere in the path. So `*/generated/*` excludes every file under a `generated` folder.
- A classpath lets VerveineJ resolve the types of the project's libraries instead of making stubs.

`#excludepath` or `#ignore`? An excluded file is not parsed at all: it is not in the model, its types are unknown to the other files, and the metrics do not count it. An ignored file is parsed, but its issues are not reported.

`#verveineJ` is only used for Java projects. Unknown options and wrong values stop `analyze` with an error.

## Visualizations

Moose-CI can export visualizations of [MooseIDE](https://github.com/moosetechnology/MooseIDE) as SVG files. Each entry of `#visualizations` writes one SVG, drawn by the MooseIDE browser of its view, without opening it:

```ston
...
#visualizations : [
		{ #view : #dsm, #of : #packages },
		{ #view : #dsm, #of : #classes, #in : '.*\\.ui\\..*' },
		{
			#view : #architecturalMap,
			#of : #packages,
			#in : 'example\\..+',
			#settings : { #layout : #tree, #weightedLinks : true }
		}
]
...
```

- `#view`: the visualization:
  - `#dsm`: Dependency Structure Matrix;
  - `#architecturalMap`: the entities nested in each other, with the dependencies between them.
- `#of`: the kind of entities shown: `#packages` or `#classes`. Stub entities (from libraries, not from your code) are left out.
- `#in` (optional): a regex on the entities' **mooseName**. It must match the whole mooseName, like the regexes of [architecture modules](rules.md?id=modules). Without `#in`, all the entities of that kind are shown.
- `#settings` (optional): settings of the view, see below.

`#visualizations` can be omitted (or set to an empty list) if you do not want any visualization.

### Settings

These are the settings of the MooseIDE browsers.

**`#architecturalMap`**

| Setting | Values | Default | Effect |
|---|---|---|---|
| `#layout` | `#flow`, `#circle`, `#grid`, `#tree`, `#force` | `#flow` | How the nodes are placed |
| `#weightedLinks` | `true`, `false` | `false` | Thicker lines, labelled with the number of dependencies |
| `#showDirectoriesAsRootNodes` | `true`, `false` | `false` | Group the top-level nodes by file directory |
| `#hideMegamorphicInvocations` | `true`, `false` | `false` | Hide calls to methods that have 10 or more implementations |
| `#hideReceivedEntities` | `true`, `false` | `false` | Show only the tags, not the entities |

**`#dsm`**

| Setting | Values | Default | Effect |
|---|---|---|---|
| `#shouldShowSelfDependencies` | `true`, `false` | `true` | Show the dependencies of an entity on itself |

### Output

The SVG files are written to `<outputPath>/visualizations/<N>-<view>-<of>.svg`, where `<N>` is the position of the entry in the list, for example `.moose-ci/report/visualizations/1-dsm-packages.svg`.

The reports include them too:

- the JSON report lists them under `visualizations`, each with a `title` (for example `DSM of classes in .*\.ui\..*`) and its `file`, relative to the report folder;
- the HTML report shows them between the summary and the issues, with a link to open each one at full size. The SVGs are embedded in the page, so the HTML report is still a single file.

An entry whose view cannot show the selected entities is skipped, with a message in the console. If `#in` matches nothing, the SVG is written but empty: check the regex against the mooseNames.

> **Architectural map:** only the selected entities that have no parent among the selected entities are drawn, and their children are folded. If you select all packages, the map shows a single node: the top package. Select the packages *inside* it instead, for example `#in : 'example\\..+'`.

### Validation

The visualizations are validated with the rest of the config. An invalid entry stops `analyze` with an error such as:

- `Unknown view #pie in visualization 1 (expected: architecturalMap dsm)`
- `visualization 1 needs #of`
- `Unknown setting #layout in visualization 1 (expected: shouldShowSelfDependencies)`
- `Wrong value #pie for setting #layout in visualization 1 (expected: circle flow force grid tree)`
