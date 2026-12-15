"
I test MCIVerveineJ: the VerveineJ command line and where the jar is taken from.
"
Class {
	#name : 'MCIVerveineJTest',
	#superclass : 'TestCase',
	#category : 'MooseCI-Tests',
	#package : 'MooseCI-Tests'
}

{ #category : 'tests' }
MCIVerveineJTest >> testCachedJarIsReusedWithoutDownloading [

	| cache jar |
	cache := FileLocator temp / ('mci-vvj-cache-' , UUID new asString).
	jar := cache ensureCreateDirectory / ('VerveineJ-' , MCIVerveineJ defaultVersion , '.jar').
	[
		jar writeStreamDo: [ :stream | stream nextPutAll: 'not a real jar' ].

		self
			assert: (MCIVerveineJ new
					 cacheDirectory: cache;
					 cachedJar)
			equals: jar.
		self assert: jar contents equals: 'not a real jar' ] ensure: [ cache deleteAll ]
]

{ #category : 'tests' }
MCIVerveineJTest >> testCommandQuotesPathsAndAsksForJson [

	| verveineJ |
	verveineJ := MCIVerveineJ new
		             jar: '/opt/vvj/VerveineJ.jar' asFileReference;
		             yourself.

	self
		assert: (verveineJ commandFor: '/my project' asFileReference output: '/tmp/out.json' asFileReference)
		equals: 'java -jar "/opt/vvj/VerveineJ.jar" -format json -alllocals -o "/tmp/out.json" "/my project"'
]
