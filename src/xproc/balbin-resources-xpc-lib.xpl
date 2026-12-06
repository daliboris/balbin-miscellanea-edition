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
		<xhtml:section xml:lang="en">
			<xhtml:h1>Resources: facsimiles and tables of entities</xhtml:h1>
			<xhtml:p>Steps for the resources of the edition: downloading the facsimiles (<xhtml:code>br:download-facsimiles</xhtml:code>), renaming exported files (<xhtml:code>br:rename-files</xhtml:code>) and converting the tables of entities to TEI with records from Wikidata (<xhtml:code>br:convert-to-tei</xhtml:code>, <xhtml:code>br:enrich-wikidata</xhtml:code>, <xhtml:code>br:get-wikidata</xhtml:code>). Used by <xhtml:code>src/run/balbin-facsimiles.xpl</xhtml:code> and <xhtml:code>src/run/balbin-resources.xpl</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Zdroje: faksimile a tabulky entit</xhtml:h1>
			<xhtml:p>Kroky pro zdroje edice: stažení faksimilí (<xhtml:code>br:download-facsimiles</xhtml:code>), přejmenování exportovaných souborů (<xhtml:code>br:rename-files</xhtml:code>) a převod tabulek entit do TEI se záznamy z Wikidat (<xhtml:code>br:convert-to-tei</xhtml:code>, <xhtml:code>br:enrich-wikidata</xhtml:code>, <xhtml:code>br:get-wikidata</xhtml:code>). Používají je <xhtml:code>src/run/balbin-facsimiles.xpl</xhtml:code> a <xhtml:code>src/run/balbin-resources.xpl</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>
	
   <!-- 
   ×××××××××××××××××××××××××××
   ×××××  PIPELINE STEP  ×××××
   ×××××××××××××××××××××××××××
   -->
	<p:declare-step type="br:rename-files" name="renaming-files">
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Rename the files</xhtml:h2>
				<xhtml:p>Renames the files of <xhtml:code>input-directory</xhtml:code>: removes <xhtml:code>Balbin-</xhtml:code> and <xhtml:code>-II</xhtml:code> from their names (<xhtml:code>dxfs:rename</xhtml:code>). Returns the list of the files with the old and new names.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Přejmenování souborů</xhtml:h2>
				<xhtml:p>Přejmenuje soubory ve složce <xhtml:code>input-directory</xhtml:code>: odstraní z jejich názvů <xhtml:code>Balbin-</xhtml:code> a <xhtml:code>-II</xhtml:code> (<xhtml:code>dxfs:rename</xhtml:code>). Na výstupu je seznam souborů se starými a novými názvy.</xhtml:p>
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
		
		<!-- TODO: the option output-directory is required but not used, the results are only on the result port. Kept for now (2026-12-06); store the results there, or drop the option. -->
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Tables of entities to TEI</xhtml:h2>
				<xhtml:p>Converts the TSV tables of <xhtml:code>input-directory</xhtml:code> to TEI lists of entities (<xhtml:code>tsv-to-xml.xsl</xhtml:code>); the beginning of the file name selects the type of entity: <xhtml:code>osoby</xhtml:code> = person, <xhtml:code>mista</xhtml:code> = place, <xhtml:code>rody</xhtml:code> = noble house. Entities with a Wikidata identifier get the record from Wikidata (<xhtml:code>br:enrich-wikidata</xhtml:code>). Returns the TEI documents.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Tabulky entit do TEI</xhtml:h2>
				<xhtml:p>Převede tabulky TSV ze složky <xhtml:code>input-directory</xhtml:code> na seznamy entit v TEI (<xhtml:code>tsv-to-xml.xsl</xhtml:code>); začátek názvu souboru určuje typ entity: <xhtml:code>osoby</xhtml:code> = osoba, <xhtml:code>mista</xhtml:code> = místo, <xhtml:code>rody</xhtml:code> = rod. Entity s identifikátorem z Wikidat dostanou záznam z Wikidat (<xhtml:code>br:enrich-wikidata</xhtml:code>). Na výstupu jsou dokumenty TEI.</xhtml:p>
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
			<xhtml:section xml:lang="en">
				<xhtml:h2>Add the Wikidata records</xhtml:h2>
				<xhtml:p>Replaces each <xhtml:code>tei:idno</xhtml:code> with <xhtml:code>@Wikidata</xhtml:code> by the result of <xhtml:code>br:get-wikidata</xhtml:code> for its identifier.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Doplnění záznamů z Wikidat</xhtml:h2>
				<xhtml:p>Nahradí každý <xhtml:code>tei:idno</xhtml:code> s atributem <xhtml:code>@Wikidata</xhtml:code> výsledkem kroku <xhtml:code>br:get-wikidata</xhtml:code> pro jeho identifikátor.</xhtml:p>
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
			<xhtml:section xml:lang="en">
				<xhtml:h2>Get a Wikidata item</xhtml:h2>
				<xhtml:p>Downloads the Wikidata item whose identifier is the text of the source element through the Wikibase REST API (<xhtml:code>https://www.wikidata.org/w/rest.php/wikibase/v1/entities/items/{id}</xhtml:code>) and returns the response.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Získání položky z Wikidat</xhtml:h2>
				<xhtml:p>Stáhne položku z Wikidat, jejímž identifikátorem je text vstupního elementu, přes Wikibase REST API (<xhtml:code>https://www.wikidata.org/w/rest.php/wikibase/v1/entities/items/{id}</xhtml:code>) a vrátí odpověď.</xhtml:p>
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
				<xhtml:h2>Download the facsimiles</xhtml:h2>
				<xhtml:p>Downloads the images of the pages from an online source to a local directory: for each <xhtml:code>tei:graphic</xhtml:code> with <xhtml:code>@source</xhtml:code> stores the image at <xhtml:code>@url</xhtml:code>, relative to <xhtml:code>output-directory</xhtml:code> (or to <xhtml:code>base-uri</xhtml:code> if the option is empty). Returns the number of the images.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Stažení faksimilí</xhtml:h2>
				<xhtml:p>Stáhne digitální kopie obrázků z on-line zdroje do lokální složky: pro každý <xhtml:code>tei:graphic</xhtml:code> s atributem <xhtml:code>@source</xhtml:code> uloží obrázek do <xhtml:code>@url</xhtml:code>, relativně ke složce <xhtml:code>output-directory</xhtml:code> (nebo k <xhtml:code>base-uri</xhtml:code>, je-li volba prázdná). Na výstupu je počet obrázků.</xhtml:p>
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