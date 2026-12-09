"
I am a data model that aggregates metrics, violations, config
"
Class {
	#name : 'MCIAnalysisReport',
	#superclass : 'Object',
	#instVars : [
		'metrics',
		'violations',
		'config',
		'visualizations'
	],
	#category : 'MooseCI-Report',
	#package : 'MooseCI-Report'
}

{ #category : 'accessing' }
MCIAnalysisReport class >> locatedEntityOf: aViolatingEntity [
	"The entity whose source file and lines locate an issue: for a dependency (an association), its source"

	^ aViolatingEntity isAssociation
		  ifTrue: [ aViolatingEntity source ]
		  ifFalse: [ aViolatingEntity ]
]

{ #category : 'instance creation' }
MCIAnalysisReport class >> newFrom: aMCIConfig metrics: aMCIMetricsReport violations: aDictionnary [

	^ self new
		  config: aMCIConfig;
		  metrics: aMCIMetricsReport;
		  violations: aDictionnary;
		  yourself
]

{ #category : 'accessing' }
MCIAnalysisReport >> config [

	^ config
]

{ #category : 'accessing' }
MCIAnalysisReport >> config: anObject [

	config := anObject
]

{ #category : 'initialization' }
MCIAnalysisReport >> initialize [ 

	super initialize. 
]

{ #category : 'accessing' }
MCIAnalysisReport >> metrics [

	^ metrics
]

{ #category : 'accessing' }
MCIAnalysisReport >> metrics: anObject [

	metrics := anObject
]

{ #category : 'as yet unclassified' }
MCIAnalysisReport >> outputDirectory [

	^ FileLocator workingDirectory / self config outputPath
]

{ #category : 'accessing' }
MCIAnalysisReport >> violations [

	^ violations
]

{ #category : 'accessing' }
MCIAnalysisReport >> violations: anObject [

	violations := anObject
]

{ #category : 'accessing' }
MCIAnalysisReport >> visualizations [
	"Each exported MCIVisualization -> its SVG file"

	^ visualizations ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
MCIAnalysisReport >> visualizations: someVisualizationFileAssociations [

	visualizations := someVisualizationFileAssociations
]

{ #category : 'writing' }
MCIAnalysisReport >> writeConsole [

	MCIConsoleReportWriter new
		report: self;
		writeOn: Stdio stdout
]

{ #category : 'writing' }
MCIAnalysisReport >> writeFiles [
	"Answer the written files"

	^ self config outputFormats collect: [ :formatKey |
			  | writer outputfile filename |
			  writer := (MCIReportWriter writerAt: formatKey) new.

			  filename := writer filename , '-' , DateAndTime now asFileNameCompatibleString , writer class fileExtension.
			  outputfile := self outputDirectory / filename.

			  writer writeReport: self toFile: outputfile.
			  outputfile ]
]
