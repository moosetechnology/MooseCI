"
I count the total lines of code of a model.
"
Class {
	#name : 'MCIPyLinesOfCodeMetric',
	#superclass : 'MCIAbstractMetric',
	#category : 'MooseCI-Python-metrics',
	#package : 'MooseCI-Python',
	#tag : 'metrics'
}

{ #category : 'accessing' }
MCIPyLinesOfCodeMetric class >> description [

	^ 'Total lines of code.'
]

{ #category : 'printing' }
MCIPyLinesOfCodeMetric class >> formatValue: aNumber [
	"In thousands from 1000 lines, rounded to one decimal: 22893 -> 22.9k, 1049 -> 1k"

	| tenths |
	aNumber < 1000 ifTrue: [ ^ aNumber printString ].
	tenths := (aNumber / 100) rounded.
	^ (tenths // 10) printString , ((tenths \\ 10) isZero
		   ifTrue: [ '' ]
		   ifFalse: [ '.' , (tenths \\ 10) printString ]) , 'k'
]

{ #category : 'accessing' }
MCIPyLinesOfCodeMetric class >> key [

	^ #loc
]

{ #category : 'accessing' }
MCIPyLinesOfCodeMetric class >> metricName [

	^ 'LOC'
]

{ #category : 'computing' }
MCIPyLinesOfCodeMetric >> compute: aMooseModel [

	^ (aMooseModel allModules collect: [ :module | module sourceAnchor lineCount ]) sum
]
