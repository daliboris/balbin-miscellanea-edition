<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:array = "http://www.w3.org/2005/xpath-functions/array"	
	xmlns:tei = "http://www.tei-c.org/ns/1.0"	
	xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
	xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0">
	
	<p:import href="../xproc/balbin-wikidata.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Konverze údajů z OpenRefine a Wikidat do TEI</xhtml:h2>
			<xhtml:p>Kroky pro transformaci údajů z OpenRefine pro další zpracování, tj. vyhledání záznamů na Wikdatech a jejich trasformaci do TEI (coby soubory s entitami)</xhtml:p>
		</xhtml:section>
	</p:documentation>
   
	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
    
	<!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
	<p:output port="result" primary="true" serialization="map {'indent' : true()}" />
	
	<!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
	<p:option name="debug-path" as="xs:anyURI?" select="'../../_/debug/openrefine-to-tei'"  />
<!--	<p:option name="debug-path" as="xs:anyURI?" select="()" />-->
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	
	<p:option name="input-directory" as="xs:anyURI" select="'../../../local/edition/entities/open-refine'" />
	<p:option name="output-directory" as="xs:anyURI" select="'../../../local/edition/entities'" />
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bne:merge-openrefine-data">
		
		<p:documentation>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Sloučit data z OpenRefine</xhtml:h2>
				<xhtml:p>Sloučí data z OpenRefine ze zpracovaných anotací do jednoho dokumentu XML.</xhtml:p>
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
		<p:output port="result" primary="true" pipe="report@result-file" />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		
		<p:option name="input-directory-path" as="xs:anyURI" required="true" />
		<p:option name="output-directory-path" as="xs:anyURI" required="true" />
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
		<p:variable name="input-directory-uri" select="p:urify($input-directory-path, $base-uri)" />
		<p:variable name="output-directory-uri" select="p:urify($output-directory-path, $base-uri)" />
	 <p:variable name="output-debug-path" select="if($debug) then $debug-path || '/merge-openrefine-data' else ()" />
	 
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:directory-list path="{$input-directory-uri}" include-filter=".*-II\.json" />
		<p:label-elements match="c:file" attribute="full-path" label="./@name" />
		<p:label-elements match="c:file" attribute="type" label="replace(./@name, '^(\w+)-(\w+).*$', '$2')" />
	 <p:label-elements match="c:file" attribute="stem" label="string-join(string-join(if(contains(./@name, '.')) then tokenize(./@name, '\.')[.][position() lt last()] else ./@name, '.'), '.')" />
	 <p:make-absolute-uris match="@full-path"/>
		<p:identity name="input-files" />
	 
	 
	 
	 <xlog:store output-directory="{$output-debug-path}" file-name="directory.xml"  base-uri="{$base-uri}" debug="{$debug}" step="0" />
		
		<p:variable name="types" select="distinct-values(//c:file/@type)" />
		
		<p:for-each>
			<p:with-input select="$types"/>
			<p:variable name="type" select="." />
			<p:for-each>
				<p:with-input select="//c:file[@type = $type]" pipe="result@input-files" />
				<p:variable name="file" select="/c:file" />
				<p:variable name="file-name" select="replace($file/@name, '\.json', '.xml')" />
				<p:load href="{$file/@full-path}" />
				<p:cast-content-type content-type="application/xml" />
			 <xlog:store output-directory="{$output-debug-path}/files/{$file/@stem}" file-name="{$file-name}"  base-uri="{$base-uri}" debug="{$debug}" step="0" />
				<p:identity message="   type: {$type} ({$file-name})" />
				<p:xslt>
					<p:with-input port="stylesheet" href="../xslt/open-refine/open-refine-json-to-xml.xsl" />
					<p:with-option name="parameters" select="map {'type' : $type}" />
				</p:xslt>
			 <xlog:store output-directory="{$output-debug-path}/files/{$file/@stem}" file-name="{$file-name}"  base-uri="{$base-uri}"  debug="{$debug}" step="5" />
			</p:for-each>
			<p:wrap-sequence wrapper="{$type}" />
			<p:variable name="root" select="//root[1]/*/name()" />
		 <xlog:store output-directory="{$output-debug-path}/{$type}" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="0" />
			<p:unwrap match="root" message="   ... root: {$root}" />
		 <xlog:store output-directory="{$output-debug-path}/{$type}" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="5" />
			<p:unwrap match="*[name() eq '{$root}']" />
		 <xlog:store output-directory="{$output-debug-path}/{$type}" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="10" />
			<p:rename match="/*" new-name="{$root}" />
		 <xlog:store output-directory="{$output-debug-path}/{$type}" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="15" />
<!--			<p:wrap wrapper="root" match="/*" />
			<xlog:store output-directory="{$debug-path}/merge-openrefine-data/files" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="20" />
			
			<xlog:store output-directory="{$debug-path}/merge-openrefine-data/files" file-name="{$type}.xml"  base-uri="{$base-uri}"  debug="{$debug}" step="0" />-->
		</p:for-each>
		<p:wrap-sequence wrapper="root" />
	 <xlog:store output-directory="{$output-debug-path}" file-name="open-refine-wikidata.xml"  base-uri="{$base-uri}"  debug="{$debug}" />
		
		<xlog:store output-directory="{$output-directory-uri}" file-name="open-refine-wikidata.xml"  base-uri="{$base-uri}"  debug="true" name="result-file" />
		<p:identity />
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bne:download-wikidata">
		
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
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
	 
	 <p:variable name="output-debug-path" select="if($debug) then $debug-path || '/download-wikidata' else ()" />
	 
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		
		<p:variable name="input-directory-uri" select="p:urify($input-directory, $base-uri)" />
		<p:variable name="output-directory-uri" select="p:urify($output-directory, $base-uri)" />
		
		<p:directory-list path="{$input-directory-uri}" include-filter=".*\.json" />
		<p:make-absolute-uris match="@name"/>
	 
	 <xlog:store output-directory="{$output-debug-path}" file-name="directory.xml"  base-uri="{$base-uri}" debug="{$debug}" step="0" />
		
		<p:for-each use-when="true()">
			<p:with-input select="//c:file"/>
			<p:variable name="file" select="/c:file" />
			<p:variable name="output-file-name" select="replace($file/@xml:base, '\.json', '.xml')" />
			<p:load href="{/c:file/@name}" message="{$output-file-name}" />
			<bne:get-wikidata main-output-directory="{$output-directory}/wikidata" base-uri="{$base-uri}" p:use-when="true()" />
			<p:store href="{$output-directory-uri}/{$output-file-name}" />
			<p:identity>
				<p:with-input pipe="result-uri" />
			</p:identity>
		</p:for-each>
		
		<p:wrap-sequence wrapper="c:result" />
		
	</p:declare-step>
	
	
<!-- 
  ×××××××××××××××××××××××××××
  ×××××  PIPELINE STEP  ×××××
  ×××××××××××××××××××××××××××
 -->
 <p:declare-step type="bne:make-register">
  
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
  <p:input port="source" primary="true" sequence="true" />
  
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
  
  
  <p:option name="entity-name-test" as="xs:string" required="true"/>
  <p:option name="list-name" as="xs:string" required="true"/>
  <p:option name="register-id" as="xs:string" required="true"/>
  <p:option name="title" as="xs:string" required="true"/>
  
  
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
    
  <!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
  
  <!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->

  <p:split-sequence>
   <p:with-option name="test" select="$entity-name-test"/>
  </p:split-sequence>
  <p:wrap-sequence wrapper="{$list-name}" name="list"/>
  
  <p:insert match="tei:standOff" position="first-child">
   <p:with-input port="source">
    <TEI xmlns="http://www.tei-c.org/ns/1.0" xml:id="{$register-id}">
     <teiHeader>
      <fileDesc>
       <titleStmt>
        <title>Local Authority File: {$title}</title>
       </titleStmt>
       <publicationStmt><p>Publication Information</p></publicationStmt>
       <sourceDesc><p>Information about the source</p></sourceDesc>
      </fileDesc>
     </teiHeader>
     <standOff/>
    </TEI>
   </p:with-input>
   <p:with-input port="insertion" pipe="result@list"/>
  </p:insert>
    
 </p:declare-step>
 
 
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bne:convert-wikidata-to-tei">
		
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
	<!--	<p:input port="source" primary="true" />
		-->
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
		
		<p:option name="input-directory" as="xs:anyURI" required="true" />
		<p:option name="output-directory" as="xs:anyURI" required="true" />
		<p:option name="force-conversion" as="xs:boolean" select="false()" />
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		
		<p:variable name="input-directory-uri" select="p:urify($input-directory, $base-uri)" />
		<p:variable name="output-directory-uri" select="p:urify($output-directory, $base-uri)" />
	 <p:variable name="output-debug-path" select="if($debug) then $debug-path || '/convert-wikidata-to-tei' else ()" />
		
		<p:directory-list path="{$input-directory-uri}" include-filter=".*\.xml" />
		<p:set-attributes match="c:file" attributes="map {'source': '', 'target' : $output-directory-uri }" />
		<p:string-replace match="c:file/@source" replace="../@name" />
		<p:make-absolute-uris match="@source"/>
		<p:string-replace match="c:file/@target" replace=". || '/items/' || ../@name" use-when="true()" />
		
	 <xlog:store output-directory="{$output-debug-path}" file-name="directory.xml"  base-uri="{$base-uri}" debug="{$debug}" step="0" />
		
		<p:for-each>
			<p:with-input select="//c:file"/>
			<p:variable name="file" select="/c:file" />
			<p:choose>
				<p:when test="not($force-conversion) and doc-available($file/@target)">
					<p:load href="{$file/@target}" />
				</p:when>
				<p:otherwise>
					<p:identity message="   ... loading {$file/@source}" use-when="false()" />
					<p:load href="{$file/@source}" />
					<bne:wikidata-to-tei debug-path="{$debug-path}" base-uri="{$base-uri}" />
					<p:store href="{$file/@target}" />
				</p:otherwise>
			</p:choose>
		</p:for-each>
		
		<p:identity name="tei-entities" />
	 
	 <bne:make-register
	  entity-name-test="/tei:person"
	  list-name="tei:listPerson"
	  register-id="pb-persons"
	  title="Person register" />
	 <p:store href="{$output-directory-uri}/persons.xml" name="persons" serialization="map {'indent' : true()}"/>
	 
	 <bne:make-register
	  entity-name-test="/tei:place"
	  list-name="tei:listPlace"
	  register-id="pb-places"
	  title="Place register">
	  <p:with-input port="source" pipe="result@tei-entities" />
	 </bne:make-register>
	 <p:store href="{$output-directory-uri}/places.xml" name="places" serialization="map {'indent' : true()}"/>
	 
	 <bne:make-register
	  entity-name-test="/tei:personGrp"
	  list-name="tei:listPerson"
	  register-id="pb-nobleHouses"
	  title="Noble houses register">
	  <p:with-input port="source" pipe="result@tei-entities" />
	 </bne:make-register>
	 <p:store href="{$output-directory-uri}/noble-houses.xml" name="noble-houses" serialization="map {'indent' : true()}"/>
	 
	 <bne:make-register
	  entity-name-test="/tei:org"
	  list-name="tei:listOrg"
	  register-id="pb-nobleHouses"
	  title="Organizations register">
	  <p:with-input port="source" pipe="result@tei-entities" />
	 </bne:make-register>
	 <p:store href="{$output-directory-uri}/organizations.xml" name="organizations" serialization="map {'indent' : true()}"/>
	 
		<p:identity>
			<p:with-input pipe="result-uri@persons result-uri@places result-uri@noble-houses result-uri@organizations" />
		</p:identity>
		
		<p:wrap-sequence wrapper="c:result" />
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bne:insert-wikidata-to-edition" name="inserting-wikidata-to-edition">
		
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
		
		<p:option name="open-refine-directory" as="xs:anyURI" required="true" />
		<p:option name="include-filter" as="xs:string" required="true" />
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="if(exists($debug-path)) then p:urify($debug-path, $base-uri) else ()" />
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		
		<p:directory-list path="{$open-refine-directory}" include-filter="{$include-filter}" />
		<p:set-attributes match="c:file" attributes="map {'source': ''}" />
		<p:string-replace match="c:file/@source" replace="../@name" />
		<p:make-absolute-uris match="@source"/>
		
		<xlog:store output-directory="{$debug-path}/insert-wikidata-to-edition" file-name="directory.xml"  base-uri="{$base-uri}" debug="{$debug}" />		
		
		<p:for-each use-when="true()">
			<p:with-input select="//c:file"/>
			<p:variable name="file" select="/c:file" />
			<p:load href="{/c:file/@source}" />
			<p:for-each>
				<p:with-input select="for $item in array:flatten(.('rows')) return $item"/>
				<p:variable name="id" select=".?ID" />
				<p:variable name="wikidata-id" select=".?WikidataID" />
					<p:identity>
						<p:with-input port="source"><bne:item id="{$id}" key="wikidata-{$wikidata-id}" wikidata="{$wikidata-id}" /></p:with-input>
					</p:identity>					
			</p:for-each>
		</p:for-each>
		<p:wrap-sequence wrapper="bne:items" />
		<p:delete match="bne:item[@wikidata[. eq '']]" />
		<p:variable name="items" select="//bne:item" />
		
		<p:xslt>
			<p:with-input port="source" pipe="source@inserting-wikidata-to-edition" />
			<p:with-input port="stylesheet" href="../xslt/wikidata/tei-add-key-to-id.xsl" />
			<p:with-option name="parameters" select="map {'items' : $items }" />
		</p:xslt>
		
		<p:add-attribute match="tei:div[@type='dedication'][@xml:id='div.01']" attribute-name="xml:id" attribute-value="div.01-ded" />
		
		<p:namespace-delete prefixes="xs array c xlog xhtml" />
		<p:identity />
		
		
	</p:declare-step>
	
	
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
 
	<bne:download-wikidata p:use-when="false()"
		input-directory="{$input-directory}" 
		output-directory="{$output-directory}"  
		debug-path="{$debug-path}" base-uri="{$base-uri}" 
	/>
	
	<bne:convert-wikidata-to-tei p:use-when="false()"  
		force-conversion="true" 
		input-directory="{$output-directory}/wikidata/xml" 
		output-directory="{$output-directory}/wikidata/tei" 
		debug-path="{$debug-path}" base-uri="{$base-uri}" 
	/>
	
	<p:group use-when="false()">
		<bne:insert-wikidata-to-edition
			open-refine-directory="{$input-directory}" 
			include-filter="^.*-00-07-.*\.json$">
			<p:with-input href="../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-00-07.xml" />
		</bne:insert-wikidata-to-edition>
		<p:store href="../../../local/edition/text/publisher/tei/miscellanea-decas-ii-liber-i-00-07.xml" serialization="map {'indent' : true()}" />
	</p:group>
	
	<p:group  use-when="false()">
		<bne:insert-wikidata-to-edition
			open-refine-directory="{$input-directory}" 
			include-filter="^.*-08-15-.*\.json$">
			<p:with-input href="../../../local/edition/text/output/tei/miscellanea-decas-ii-liber-i-08-15.xml" />
		</bne:insert-wikidata-to-edition>
		<p:store href="../../../local/edition/text/publisher/tei/miscellanea-decas-ii-liber-i-08-15.xml" serialization="map {'indent' : true()}" />
	</p:group>
	
	<bne:merge-openrefine-data p:use-when="true()" 
		input-directory-path="{$input-directory}" 
		output-directory-path="{$output-directory}" 
		debug-path="{$debug-path}" base-uri="{$base-uri}" />
	
</p:declare-step>

