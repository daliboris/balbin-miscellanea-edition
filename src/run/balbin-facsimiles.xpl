<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:br="https://www.daliboris.cz/ns/xproc/balbin/resources"
	xmlns:err="http://www.w3.org/ns/xproc-error"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:tei = "http://www.tei-c.org/ns/1.0"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.1">
	
	<p:import href="../xproc/balbin-resources-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h1></xhtml:h1>
			<xhtml:p></xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Stažení faksimile</xhtml:h1>
			<xhtml:p>Stáhne faksimile (digitální obrázky stránek) z veřejně dostupných serverů a uloží je na lokálním disku na základě hodnot atributů v elementu <xhtml:b>&lt;tei:graphic&gt;</xhtml:b>.</xhtml:p>
		</xhtml:section>
	</p:documentation>
	
	<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
	-->
	<p:input port="source" primary="true"/>
   
	<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
	-->
	<p:output port="result" primary="true" />
	
	<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
	-->
	<p:option name="debug-path" select="()" as="xs:string?" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
	<p:option name="output-directory" as="xs:anyURI?" select="()"/>
	
	<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
	-->
	<p:variable name="debug" select="$debug-path || '' ne ''" />
	<p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) then () else p:urify($debug-path, $base-uri)" />
	
	
	<!--
			*******************
			** PIPELINE BODY **
			*******************
	-->
	<br:download-facsimiles output-directory="{$output-directory}" debug-path="{$debug-path}" base-uri="{$base-uri}" />

</p:declare-step>
