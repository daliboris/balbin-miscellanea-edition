<p:library  xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema" 
	xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
	xmlns:fs="https://www.daliboris.cz/ns/file-system"
	xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
	xmlns:br="https://www.daliboris.cz/ns/xproc/balbin/resources"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:tei = "http://www.tei-c.org/ns/1.0"	
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0">
	
	
	<p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section>
			<xhtml:h1></xhtml:h1>
			<xhtml:p></xhtml:p>
		</xhtml:section>
	</p:documentation>
	
   <!-- 
   ×××××××××××××××××××××××××××
   ×××××  PIPELINE STEP  ×××××
   ×××××××××××××××××××××××××××
   -->
	<p:declare-step type="br:rename-files" name="renaming-files">
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
		</p:documentation>
		
	 <!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
   -->
<!--		<p:input  port="source" primary="true" />-->
		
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
		<p:option name="input-directory" as="xs:anyURI" required="true" />
		
		<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   -->
		<p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) 
			then () 
			else p:urify($debug-path, $base-uri)" />
		<p:variable name="input-directory-uri" select="p:urify($input-directory, $base-uri)" />
		
		
	 <!--
   *******************
   ** PIPELINE BODY **
   *******************
   -->
		<p:directory-list path="{$input-directory-uri}" />
		<dxfs:file-details />
		<xlog:store output-directory="{$debug-path-uri}/rename-files" debug="{$debug}" file-name="directory-list.xml" step="1" />
		
		<p:viewport match="c:file">
			<p:variable name="full-path" select="/c:file/@full-path" />
			<p:variable name="name" select="/c:file/@name" />
			<p:variable name="new-name" select="replace($name, '(Balbin-|-II)', '')" />
			<p:add-attribute attribute-name="new-name" attribute-value="{$new-name}"></p:add-attribute>
			<p:add-attribute attribute-name="new-full-path" attribute-value="{replace($full-path, $name, $new-name)}" />
		</p:viewport>
		
		<xlog:store output-directory="{$debug-path-uri}/rename-files" debug="{$debug}" file-name="directory-list.xml" step="5" />
		
		<dxfs:rename />
		<xlog:store output-directory="{$debug-path-uri}/rename-page-images" debug="{$debug}" file-name="directory-list.xml" step="10" />
		
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="br:convert-to-tei" name="convertin-to-tei">
		
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
<!--		<p:input port="source" primary="true" />-->
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		<p:option name="input-directory" as="xs:anyURI" required="true" />
		<p:option name="output-directory" as="xs:anyURI" required="true" />
		
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) 
			then () 
			else p:urify($debug-path, $base-uri)" />
		<p:variable name="input-directory-uri" select="p:urify($input-directory, $base-uri)" />
		<p:variable name="output-directory-uri" select="p:urify($output-directory, $base-uri)" />
		<p:variable name="name-to-entity" select="map {
			'osoby' : 'person', 
			'mista' : 'place' , 
			'rody' : 'noble-house' }" 
		/>
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:directory-list path="{$input-directory-uri}" />
		<dxfs:file-details />
		<p:for-each>
			<p:with-input select="//c:file"/>
			<p:variable name="full-path" select="/c:file/@full-path" />
			<p:variable name="stem" select="/c:file/@stem/data()" />
			<p:variable name="name" select="if(contains($stem, '-')) then substring-before($stem, '-') else $stem" />
			<p:xslt message="   .... {$name} : {$name-to-entity?($name)}; {$full-path}">
				<p:with-input port="stylesheet" href="../xslt/resources/tsv-to-xml.xsl" />
				<p:with-option name="parameters" select="map {
					'csv-uri' : $full-path, 
					'item-name' :  $name-to-entity?($name) }" />
			</p:xslt>
			
			<xlog:store output-directory="{$debug-path-uri}/convert-to-tei" debug="{$debug}" file-name="{$name}.xml" step="1" />
			
			<br:enrich-wikidata debug-path="{$debug-path}" base-uri="{$base-uri}" />
			
			<xlog:store output-directory="{$debug-path-uri}/convert-to-tei" debug="{$debug}" file-name="{$name}.xml" step="5" />
			
		</p:for-each>
		
		
		
	</p:declare-step>
	
	
	<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="br:enrich-wikidata" name="enriching-wikidata">
		
		
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
				<p:input port="source" primary="true" />
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		
		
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
		<p:viewport match="tei:idno[@Wikidata]">
			<p:variable name="original" select="/tei:idno" />
			
			<br:get-wikidata debug-path="{$debug-path}" base-uri="{$base-uri}" />
			
		</p:viewport>
		
	</p:declare-step>
	
	<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="br:get-wikidata" name="getting-wikidata">
		
		
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
		<p:input port="source" primary="true" />
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" as="xs:boolean" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" as="xs:anyURI?" select="if(empty($debug-path)) 
			then () 
			else p:urify($debug-path, $base-uri)" />
		
		<p:variable name="url-template" select="'https://www.wikidata.org/w/rest.php/wikibase/v1/entities/items/[[id]]'" />

		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:variable name="id" select="/*/normalize-space()" />
		<p:variable name="url" select="replace($url-template, '\[\[.*[^\]]\]\]', $id)" />
		<p:http-request href="{$url}" />
		<xlog:store output-directory="{$debug-path-uri}/get-wikidata" debug="{$debug}" file-name="{$id}.json" step="1" />
		
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="br:download-facsimiles" name="downloading-facsimiles">
		
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Stažení faksimilí</xhtml:h2>
				<xhtml:p>Stáhne digitální kopie obrázků z on-line zdroje do lokální složky.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
		<p:input port="source" primary="true" />
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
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
		<p:variable name="debug-path-uri" select="p:urify($debug-path, $base-uri)" />
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:for-each>
			<p:with-input select="//tei:graphic[@source]"/>
			<p:variable name="target" select="/tei:graphic/@url" />
			<p:variable name="target-uri" select="if(empty($output-directory)) 
				then p:urify($target, $base-uri) 
				else p:urify($output-directory || '/' || $target, $base-uri) " />
			<p:http-request href="{/tei:graphic/@source}">
				<p:with-input port="source"><p:empty /></p:with-input>
			</p:http-request>
			<p:store href="{$target-uri}" message="   ... storing to {$target} ({$target-uri})" />
		</p:for-each>
		<p:count />
		<p:identity />
		
	</p:declare-step>
	
	
</p:library>