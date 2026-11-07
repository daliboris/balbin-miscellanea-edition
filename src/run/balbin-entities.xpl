<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:laud="https://www.mzk.cz/ns/libri-augmentati/udpipe/1.0"
	xmlns:lar="https://www.mzk.cz/ns/libri-augmentati/report/1.0"
	xmlns:las="https://www.mzk.cz/ns/libri-augmentati/settings/1.0"
	xmlns:lad="https://www.mzk.cz/ns/libri-augmentati/documents/1.0"
	xmlns:lax="https://www.mzk.cz/ns/libri-augmentati/xproc/1.0"
	xmlns:lat="https://www.mzk.cz/ns/libri-augmentati/tei/1.0"
	xmlns:tei = "http://www.tei-c.org/ns/1.0" 
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0"
	name="enriching-by-morphology">
	
	<p:import href="../includes/libri-augmentati/src/xproc/udpipe.xpl" />
	<p:import href="../includes/libri-augmentati/src/xproc/tei.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Morfologická analýza entit</xhtml:h2>
			<xhtml:p>Odesílá výrazy označující entity, jak se vyskytují v textu, na UDPipe a zpracovává jejich reprezentativní podobu.</xhtml:p>
			<xhtml:p>Každý typ entity se zpracovávvá samostatně.</xhtml:p>
		</xhtml:section>
	</p:documentation>
   
	<!-- INPUT PORTS -->
	<p:input  port="source" primary="true" sequence="true" href="../data/named-entities-nlp-config.xml">
		<p:documentation>
			<xhtml:section xml:lang="en"><xhtml:p>Sequence of virtual documents.</xhtml:p></xhtml:section>
			<xhtml:section xml:lang="cs"><xhtml:p>Sekvence virtuálních dokumentů.</xhtml:p></xhtml:section>
		</p:documentation>
	</p:input>
	
	<p:input  port="settings" primary="false" href="../includes/libri-augmentati/src/settings/services.xml">
		<p:documentation>
			<xhtml:section xml:lang="en"><xhtml:p>Settings for web services for enrichment.</xhtml:p></xhtml:section>
			<xhtml:section xml:lang="cs"><xhtml:p>Nastavení webových služeb pro obohacení.</xhtml:p></xhtml:section>
		</p:documentation>
	</p:input>
	
	<p:input  port="report-in">
		<p:inline><lar:report /></p:inline>
	</p:input>
	
	<!-- OUTPUT PORTS -->
	<p:output port="result" primary="true" sequence="true" pipe="result@final" />
	<p:output port="report" pipe="result@report-final" />
	
	<!-- OPTIONS -->
	<p:option name="debug-path" as="xs:string?" select="'../../_/debug'" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
	<p:option name="output-directory" as="xs:string" select="'../../../local/edition/entities/data'" />
	<p:option name="document-id" as="xs:string" select="'named-entities'" />
	<p:option name="chapters" as="xs:string" select="'17-19'" />
	
	
	<!-- VARIABLES -->
	<p:variable name="debug" select="$debug-path || '' ne ''" />
	<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
	<p:variable name="output-directory-uri" select="resolve-uri($output-directory, $base-uri)" />
	
	<p:label-elements match="lad:page/lad:resource" attribute="local-uri" label="replace(./@local-uri, 'output/open-refine/', 'output/open-refine/' || '{$chapters}' || '/')" />
	<p:label-elements match="lad:page/lad:resource" attribute="local-path" label="replace(./@local-path, 'output/open-refine/', 'output/open-refine/' || '{$chapters}' || '/')" />
	
	<p:identity name="resources" />
	
	<p:if test="$debug">
		<p:store href="{$debug-path-uri}/tei/udpipe/00-resources.xml" />
	</p:if>
	
	<!-- PIPELINE BODY -->
	<p:insert position="last-child" name="report-start">
		<p:with-input port="source" pipe="report-in@enriching-by-morphology" />
		<p:with-input port="insertion">
			<p:inline><lax:step type="lae:enrich-by-morphology" start="{current-dateTime()}" /></p:inline>
		</p:with-input>
	</p:insert>
	
	<p:file-delete href="{$output-directory}/named-entities/udpipe" recursive="true" />
	
	<laud:get-udpipe-analyses 
		output-directory="{$output-directory}/{$document-id}" 
		debug-path="{$debug-path}" 
		base-uri="{$base-uri}"
		name="udpipe-analysis">
<!--		<p:with-input port="source" pipe="source@enriching-by-morphology" select="/lad:documents/lad:document" />-->
		<p:with-input port="source" pipe="result@resources" select="/lad:documents/lad:document" />
		<p:with-input port="settings" pipe="settings@enriching-by-morphology" />
		<p:with-input port="report-in" pipe="result@report-start" />
	</laud:get-udpipe-analyses>
	
	<p:for-each>
		<p:with-input select="//lad:pages/lad:page"/>
		<p:variable name="page"    select="/lad:page" />
		<p:variable name="udpipe"  select="$page/lad:resource[@type='udpipe'][@local-file-exists='true']" />
		
		<!--		<p:variable name="file-stem" select="format-integer($page/@order, '0000')" />-->
		<p:variable name="file-stem" select="$page/@title" />
		<p:variable name="result-file-name" select="concat($file-stem, '.xml')" />
		
		<lat:convert-udpipe-to-tei name="udpipe-tei"
			debug-path="{$debug-path}" 
			base-uri="{$base-uri}"
			page-number="{$page/@title}"
			>
			<p:with-input port="source" href="{$udpipe/@local-uri}" />
			<p:with-input port="report-in" pipe="report@udpipe-analysis" />
		</lat:convert-udpipe-to-tei>
		<p:if test="$debug">
			<p:store href="{$debug-path-uri}/tei/udpipe/01-{$result-file-name}" />
		</p:if>
		
		<p:xslt>
			<p:with-input port="stylesheet" href="../xslt/open-refine/tei-fix-split.xsl" />
		</p:xslt>
		<p:if test="$debug">
			<p:store href="{$debug-path-uri}/tei/udpipe/02-{$result-file-name}" />
		</p:if>
		
		<p:xslt>
			<p:with-input port="stylesheet" href="../xslt/open-refine/tei-fix-s-order.xsl" />
		</p:xslt>
		<p:if test="$debug">
			<p:store href="{$debug-path-uri}/tei/udpipe/03-{$result-file-name}" />
		</p:if>
		
		<p:xslt>
			<p:with-input port="stylesheet" href="../xslt/open-refine/tei-get-norm-name.xsl" />
		</p:xslt>
		<p:if test="$debug">
			<p:store href="{$debug-path-uri}/tei/udpipe/{$result-file-name}" />
		</p:if>
		
		<p:store href="{$output-directory-uri}/{$result-file-name}" message="  ... storing {$output-directory-uri}/{$result-file-name}" />
		
	</p:for-each>

	<p:namespace-delete prefixes="laud xs xhtml" use-when="false()" />
	<p:identity name="final" use-when="false()" />
	
	<p:add-attribute match="lax:step[@type='lae:enrich-by-morphology'][not(@end)]" 
		attribute-name="end" 
		attribute-value="{current-dateTime()}"
		name="report-final">
		<p:with-input port="source" pipe="result@report-start" />
	</p:add-attribute>
	
	<p:identity name="final" />

</p:declare-step>
