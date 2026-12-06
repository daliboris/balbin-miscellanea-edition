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
			<xhtml:h1>Download of the facsimiles</xhtml:h1>
			<xhtml:p>Downloads the facsimiles (digital images of the pages) from publicly available servers and stores them
				on the local disk, as described by the attributes of the elements <xhtml:b>&lt;tei:graphic&gt;</xhtml:b>:
				<xhtml:code>@source</xhtml:code> is the URL of the image, <xhtml:code>@url</xhtml:code> the path of the
				local copy, relative to <xhtml:code>output-directory</xhtml:code>.</xhtml:p>
			<xhtml:p>Run from the repository: <xhtml:code>src/scripts/facsimiles.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Stažení faksimile</xhtml:h1>
			<xhtml:p>Stáhne faksimile (digitální obrázky stránek) z veřejně dostupných serverů a uloží je na lokálním disku
				na základě hodnot atributů v elementu <xhtml:b>&lt;tei:graphic&gt;</xhtml:b>: <xhtml:code>@source</xhtml:code>
				je adresa obrázku, <xhtml:code>@url</xhtml:code> cesta k lokální kopii relativní k
				<xhtml:code>output-directory</xhtml:code>.</xhtml:p>
			<xhtml:p>Spuštění z repozitáře: <xhtml:code>src/scripts/facsimiles.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>
	
	<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
	-->
	<p:input port="source" primary="true">
		<p:documentation>
			<xhtml:section xml:lang="en"><xhtml:p>TEI document with the list of facsimiles (<xhtml:code>tei:graphic</xhtml:code>).</xhtml:p></xhtml:section>
			<xhtml:section xml:lang="cs"><xhtml:p>Dokument TEI se seznamem faksimilí (<xhtml:code>tei:graphic</xhtml:code>).</xhtml:p></xhtml:section>
		</p:documentation>
		<p:document href="../data/facsimiles.xml" />
	</p:input>
   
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
	<!-- directory the paths in tei:graphic/@url are relative to; relative to this pipeline -->
	<p:option name="output-directory" as="xs:anyURI?" select="'../../../local/edition'"/>
	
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
