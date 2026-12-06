<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0" name="finding-redacted-entity">

	
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h2>Redacted entities</xhtml:h2>
			<xhtml:p>Finds in the redacted version of the text (port <xhtml:code>redaction</xhtml:code>) the entities defined in the first version of the text (port <xhtml:code>source</xhtml:code>, the version used for the annotation) with <xhtml:code>src/xquery/find-original-entity.xquery</xhtml:code>, and stores the pairs in <xhtml:code>text/output/open-refine/paired-2.xml</xhtml:code> of <xhtml:code>local/edition</xhtml:code>. The files are set in the ports of the pipeline.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Zredigované entity</xhtml:h2>
			<xhtml:p>V redigované verzi textu (port <xhtml:code>redaction</xhtml:code>) najde entity, které jsou definovány v první verzi textu (port <xhtml:code>source</xhtml:code>, verze, která sloužila pro anotaci), pomocí <xhtml:code>src/xquery/find-original-entity.xquery</xhtml:code> a dvojice uloží do <xhtml:code>text/output/open-refine/paired-2.xml</xhtml:code> ve složce <xhtml:code>local/edition</xhtml:code>. Soubory se nastavují v portech pipeliny.</xhtml:p>
		</xhtml:section>
	</p:documentation>
   
	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
  <p:input port="source" primary="true" 
  	href="../../../local/edition/text/output/open-refine/miscellanea-decas-ii-liber-i-08-15.xml" />
  
	<p:input port="redaction" primary="false" 
		href="../../../local/edition/text/output/open-refine/miscellanea-decas-ii-liber-i-08-10.xml" />
   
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
	<p:option name="debug-path" as="xs:anyURI?" select="()" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	
	<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
	<p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
	<p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) 
		then () 
		else p:urify($debug-path, $base-uri)" />
	
	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->

	<p:variable name="original" select="/root" pipe="source@finding-redacted-entity" />
	<p:variable name="redacted" select="/root" pipe="redaction@finding-redacted-entity" />

		<p:xquery>
			<p:with-input port="query" href="../xquery/find-original-entity.xquery" />
			<p:with-option name="parameters" select="map {'redacted' : $redacted, 'original' : $original }"  />
		</p:xquery>
	<p:store href="../../../local/edition/text/output/open-refine/paired-2.xml" serialization="map{'indent' : true()}" />
	
	<p:identity>
		<p:with-input pipe="result-uri" />
	</p:identity>
	

</p:declare-step>
