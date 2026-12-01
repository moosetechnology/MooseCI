Class {
	#name : 'MCIPyMetricsTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Python-Tests',
	#package : 'MooseCI-Python-Tests'
}

{ #category : 'tests' }
MCIPyMetricsTest >> testLinesOfCodeAreShownInThousands [

	self assert: (MCIPyLinesOfCodeMetric formatValue: 999) equals: '999'.
	self assert: (MCIPyLinesOfCodeMetric formatValue: 1000) equals: '1k'.
	self assert: (MCIPyLinesOfCodeMetric formatValue: 1049) equals: '1k'.
	self assert: (MCIPyLinesOfCodeMetric formatValue: 22893) equals: '22.9k'
]

{ #category : 'tests' }
MCIPyMetricsTest >> testPythonMetrics [

	self assert: MCIMetrics pythonMetrics equals: #( #files #loc #classes )
]
