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
	
	<p:import href="../xproc/balbin-wikidata-xpc-lib.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h2>Conversion of OpenRefine and Wikidata data to TEI</xhtml:h2>
			<xhtml:p>Steps that process the JSON exports of OpenRefine projects (one file per entity type and range
				of chapters, stored in <xhtml:code>input-directory</xhtml:code>): download the Wikidata records,
				convert them to TEI registers, embed the registers into the TEI text and merge the exports into one XML
				document.</xhtml:p>
			<xhtml:p>The option <xhtml:code>stages</xhtml:code> (space-separated, default all) selects the stages; they
				always run in this order:</xhtml:p>
			<xhtml:ol>
				<xhtml:li><xhtml:code>bne:download-wikidata</xhtml:code> – for every JSON file downloads the Wikidata
					records of its <xhtml:code>WikidataID</xhtml:code>s
					(<xhtml:code>{output-directory}/wikidata/…</xhtml:code>).</xhtml:li>
				<xhtml:li><xhtml:code>bne:convert-wikidata-to-tei</xhtml:code> – converts the downloaded records to
					TEI entities, adds entities for the rows without a <xhtml:code>WikidataID</xhtml:code> (local keys
					<xhtml:code>balbin-…</xhtml:code>, from the ranges in <xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>)
					and builds the registers <xhtml:code>persons.xml</xhtml:code>,
					<xhtml:code>places.xml</xhtml:code>, <xhtml:code>noble-houses.xml</xhtml:code> and
					<xhtml:code>organizations.xml</xhtml:code> for TEI Publisher.</xhtml:li>
				<xhtml:li>Inserting the identifiers into the edition as <xhtml:code>@key="wikidata-Q…"</xhtml:code>
					(step <xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>) is a separate pipeline,
					<xhtml:code>balbin-insert-wikidata.xpl</xhtml:code>, configured by
					<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>.</xhtml:li>
				<xhtml:li><xhtml:code>bne:embed-registers</xhtml:code> (stage <xhtml:code>embed</xhtml:code>) – copies the
					lists of the registers into the <xhtml:code>tei:standOff</xhtml:code> of the keyed texts of the transfers
					(<xhtml:code>bne:transfer/@result</xhtml:code>) and stores them with the suffix
					<xhtml:code>.full.xml</xhtml:code>.</xhtml:li>
				<xhtml:li><xhtml:code>bne:merge-openrefine-data</xhtml:code> – merges all <xhtml:code>*-II.json</xhtml:code>
					exports into one XML document <xhtml:code>{output-directory}/open-refine-wikidata.xml</xhtml:code>
					(reused when annotating further chapters).</xhtml:li>
			</xhtml:ol>
			<xhtml:p>Run from <xhtml:code>src/run</xhtml:code> with <xhtml:code>./openrefine-to-tei.ps1 [-Stages convert]
				[-DebugOutput]</xhtml:code>, or <xhtml:code>Morgana "-config=config.xml" balbin-openrefine-to-tei.xpl
				"-option:stages=download convert"</xhtml:code>. Other options: <xhtml:code>configuration</xhtml:code>
				(default <xhtml:code>../data/wikidata-insertion.xml</xhtml:code>), <xhtml:code>force-conversion</xhtml:code>
				(default true; false reuses the cached TEI entities), <xhtml:code>input-directory</xhtml:code>,
				<xhtml:code>output-directory</xhtml:code>, <xhtml:code>debug-path</xhtml:code>. The result port lists
				the outputs of each stage run (<xhtml:code>c:result/@stage</xhtml:code>).</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Konverze údajů z OpenRefine a Wikidat do TEI</xhtml:h2>
			<xhtml:p>Kroky pro transformaci údajů z OpenRefine pro další zpracování, tj. vyhledání záznamů na Wikdatech a jejich trasformaci do TEI (coby soubory s entitami)</xhtml:p>
			<xhtml:p>Volba <xhtml:code>stages</xhtml:code> (oddělené mezerou, výchozí všechny) vybírá fáze; spouštějí se
				vždy v tomto pořadí:</xhtml:p>
			<xhtml:ol>
				<xhtml:li><xhtml:code>bne:download-wikidata</xhtml:code> – pro každý soubor JSON stáhne záznamy z Wikidat
					podle sloupce <xhtml:code>WikidataID</xhtml:code>.</xhtml:li>
				<xhtml:li><xhtml:code>bne:convert-wikidata-to-tei</xhtml:code> – převede stažené záznamy na entity TEI,
					přidá entity pro řádky bez <xhtml:code>WikidataID</xhtml:code> (lokální klíče <xhtml:code>balbin-…</xhtml:code>,
					z rozsahů v <xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) a vytvoří rejstříky osob, míst,
					rodů a institucí pro TEI Publisher.</xhtml:li>
				<xhtml:li>Vložení identifikátorů do edice jako <xhtml:code>@key="wikidata-Q…"</xhtml:code> (krok
					<xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>) je samostatná pipeline
					<xhtml:code>balbin-insert-wikidata.xpl</xhtml:code> s konfigurací
					<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>.</xhtml:li>
				<xhtml:li><xhtml:code>bne:embed-registers</xhtml:code> (fáze <xhtml:code>embed</xhtml:code>) – zkopíruje
					seznamy z rejstříků do <xhtml:code>tei:standOff</xhtml:code> textů s klíči vzniklých přenosem
					(<xhtml:code>bne:transfer/@result</xhtml:code>) a uloží je s příponou <xhtml:code>.full.xml</xhtml:code>.</xhtml:li>
				<xhtml:li><xhtml:code>bne:merge-openrefine-data</xhtml:code> – sloučí všechny exporty
					<xhtml:code>*-II.json</xhtml:code> do jednoho dokumentu
					<xhtml:code>{output-directory}/open-refine-wikidata.xml</xhtml:code>.</xhtml:li>
			</xhtml:ol>
			<xhtml:p>Spuštění ze složky <xhtml:code>src/run</xhtml:code>: <xhtml:code>./openrefine-to-tei.ps1 [-Stages convert]
				[-DebugOutput]</xhtml:code> nebo <xhtml:code>Morgana "-config=config.xml" balbin-openrefine-to-tei.xpl
				"-option:stages=download convert"</xhtml:code>. Další volby: <xhtml:code>configuration</xhtml:code>
				(výchozí <xhtml:code>../data/wikidata-insertion.xml</xhtml:code>), <xhtml:code>force-conversion</xhtml:code>
				(výchozí true; false znovu použije uložené entity TEI), <xhtml:code>input-directory</xhtml:code>,
				<xhtml:code>output-directory</xhtml:code>, <xhtml:code>debug-path</xhtml:code>.</xhtml:p>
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
	<!-- e.g. '../../_/debug/openrefine-to-tei' (the launchers pass it with -DebugOutput / -debug) -->
	<p:option name="debug-path" as="xs:string?" select="()" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />

	<!-- space-separated stages to run, always in this order: download convert embed merge -->
	<p:option name="stages" as="xs:string" select="'download convert embed merge'" />
	<!-- configuration of the ranges; its rows without a WikidataID become local entities of the registers -->
	<p:option name="configuration" as="xs:string" select="'../data/wikidata-insertion.xml'" />
	<!-- false = reuse the TEI entities cached in {output-directory}/wikidata/tei/items -->
	<p:option name="force-conversion" as="xs:boolean" select="true()" />
	
	<p:option name="input-directory" as="xs:anyURI" select="'../../../local/edition/entities/open-refine'" />
	<p:option name="output-directory" as="xs:anyURI" select="'../../../local/edition/entities'" />
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bne:merge-openrefine-data">
		
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Merge OpenRefine data</xhtml:h2>
				<xhtml:p>Converts every <xhtml:code>*-II.json</xhtml:code> export in <xhtml:code>input-directory-path</xhtml:code>
					to XML (<xhtml:code>open-refine-json-to-xml.xsl</xhtml:code>), groups the files by entity type
					(the second hyphen-separated part of the file name, e.g. <xhtml:code>osoby</xhtml:code>,
					<xhtml:code>mista</xhtml:code>) and stores the merged document as
					<xhtml:code>open-refine-wikidata.xml</xhtml:code> in <xhtml:code>output-directory-path</xhtml:code>.
					The result port carries the URI of the stored file.</xhtml:p>
			</xhtml:section>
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
			<xhtml:section xml:lang="en">
				<xhtml:h2>Download Wikidata</xhtml:h2>
				<xhtml:p>For every JSON file in <xhtml:code>input-directory</xhtml:code> calls
					<xhtml:code>bne:get-wikidata</xhtml:code> (downloads the records into
					<xhtml:code>{output-directory}/wikidata</xhtml:code>) and stores the step's result as an XML file
					of the same name in <xhtml:code>output-directory</xhtml:code>. The result port lists the stored
					files in <xhtml:code>c:result</xhtml:code>.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Stažení Wikidat</xhtml:h2>
				<xhtml:p>Pro každý soubor JSON ve složce <xhtml:code>input-directory</xhtml:code> zavolá
					<xhtml:code>bne:get-wikidata</xhtml:code> (stáhne záznamy do
					<xhtml:code>{output-directory}/wikidata</xhtml:code>) a výsledek uloží jako soubor XML stejného
					jména do <xhtml:code>output-directory</xhtml:code>.</xhtml:p>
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
   <xhtml:section xml:lang="en">
    <xhtml:h2>Make a register</xhtml:h2>
    <xhtml:p>From the sequence of TEI entities on the source port keeps those matching
     <xhtml:code>entity-name-test</xhtml:code> (e.g. <xhtml:code>/tei:person</xhtml:code>), wraps them in
     <xhtml:code>list-name</xhtml:code> and inserts the list into the <xhtml:code>standOff</xhtml:code> of a new
     TEI document with <xhtml:code>@xml:id</xhtml:code> <xhtml:code>register-id</xhtml:code> and the given
     <xhtml:code>title</xhtml:code>.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Vytvoření rejstříku</xhtml:h2>
    <xhtml:p>Ze sekvence entit TEI na vstupu vybere ty, které odpovídají testu <xhtml:code>entity-name-test</xhtml:code>,
     obalí je prvkem <xhtml:code>list-name</xhtml:code> a vloží do <xhtml:code>standOff</xhtml:code> nového
     dokumentu TEI s identifikátorem <xhtml:code>register-id</xhtml:code> a názvem <xhtml:code>title</xhtml:code>.</xhtml:p>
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
			<xhtml:section xml:lang="en">
				<xhtml:h2>Convert Wikidata to TEI</xhtml:h2>
				<xhtml:p>Converts every downloaded Wikidata record (<xhtml:code>*.xml</xhtml:code> in
					<xhtml:code>input-directory</xhtml:code>) to a TEI entity with <xhtml:code>bne:wikidata-to-tei</xhtml:code>
					and caches it in <xhtml:code>{output-directory}/items</xhtml:code>; a cached file is reused unless
					<xhtml:code>force-conversion</xhtml:code> is true. When <xhtml:code>configuration</xhtml:code> is set
					(<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>), it adds TEI entities for the rows of the
					OpenRefine exports without a <xhtml:code>WikidataID</xhtml:code>
					(<xhtml:code>bne:collect-open-refine-items</xhtml:code>, <xhtml:code>bne:make-local-entities</xhtml:code>;
					the same local keys as <xhtml:code>balbin-insert-wikidata.xpl</xhtml:code> inserts into the edition).
					From all entities it builds the registers
					<xhtml:code>persons.xml</xhtml:code>, <xhtml:code>places.xml</xhtml:code>,
					<xhtml:code>noble-houses.xml</xhtml:code> and <xhtml:code>organizations.xml</xhtml:code> in
					<xhtml:code>output-directory</xhtml:code>. The result port lists the stored registers in
					<xhtml:code>c:result</xhtml:code>.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Konverze Wikidat do TEI</xhtml:h2>
				<xhtml:p>Každý stažený záznam z Wikidat převede pomocí <xhtml:code>bne:wikidata-to-tei</xhtml:code>
					na entitu TEI a uloží ji do <xhtml:code>{output-directory}/items</xhtml:code>; uložený soubor se
					znovu použije, pokud <xhtml:code>force-conversion</xhtml:code> není true. Je-li nastavena volba
					<xhtml:code>configuration</xhtml:code> (<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>), přidá
					entity TEI pro řádky exportů OpenRefine bez <xhtml:code>WikidataID</xhtml:code>
					(<xhtml:code>bne:collect-open-refine-items</xhtml:code>, <xhtml:code>bne:make-local-entities</xhtml:code>;
					se stejnými lokálními klíči, jaké do edice vkládá <xhtml:code>balbin-insert-wikidata.xpl</xhtml:code>).
					Ze všech entit vytvoří
					rejstříky osob, míst, rodů a institucí v <xhtml:code>output-directory</xhtml:code>.</xhtml:p>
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
		<!-- configuration of the ranges (wikidata-insertion.xml); when set, entities without a Wikidata record are added -->
		<p:option name="configuration" as="xs:string?" select="()" />
		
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
		<p:identity name="wikidata-entities" />

		<p:choose name="local-entities">
			<p:when test="exists($configuration)">
				<p:output port="result" sequence="true" />
				<p:load href="{p:urify($configuration, $base-uri)}" />
				<bne:collect-open-refine-items base-uri="{$base-uri}">
					<p:with-option name="debug-path" select="$output-debug-path" />
				</bne:collect-open-refine-items>
				<bne:make-local-entities base-uri="{$base-uri}">
					<p:with-option name="debug-path" select="$output-debug-path" />
				</bne:make-local-entities>
			</p:when>
			<p:otherwise>
				<p:output port="result" sequence="true" />
				<p:identity>
					<p:with-input><p:empty /></p:with-input>
				</p:identity>
			</p:otherwise>
		</p:choose>

		<p:identity name="tei-entities">
			<p:with-input pipe="result@wikidata-entities result@local-entities" />
		</p:identity>
	 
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
	<p:declare-step type="bne:embed-registers">

		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Embed the registers into the text</xhtml:h2>
				<xhtml:p>Loads the registers <xhtml:code>persons.xml</xhtml:code>, <xhtml:code>places.xml</xhtml:code>,
					<xhtml:code>noble-houses.xml</xhtml:code> and <xhtml:code>organizations.xml</xhtml:code> from
					<xhtml:code>registers-directory</xhtml:code> (the output of
					<xhtml:code>bne:convert-wikidata-to-tei</xhtml:code>) and copies their lists
					(<xhtml:code>tei:listPerson</xhtml:code>, <xhtml:code>tei:listPlace</xhtml:code>,
					<xhtml:code>tei:listOrg</xhtml:code>) into the <xhtml:code>tei:standOff</xhtml:code> of the TEI text
					(<xhtml:code>tei-embed-registers.xsl</xhtml:code>). The texts are the results of the transfers
					(<xhtml:code>bne:transfer/@result</xhtml:code>) in <xhtml:code>configuration</xhtml:code>; each new
					document is stored next to its text with the suffix <xhtml:code>.full.xml</xhtml:code> (e.g.
					<xhtml:code>miscellanea-decas-ii-liber-i-00-19.full.xml</xhtml:code>). The result port lists the
					stored files in <xhtml:code>c:result</xhtml:code>.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Vložení rejstříků do textu</xhtml:h2>
				<xhtml:p>Načte rejstříky <xhtml:code>persons.xml</xhtml:code>, <xhtml:code>places.xml</xhtml:code>,
					<xhtml:code>noble-houses.xml</xhtml:code> a <xhtml:code>organizations.xml</xhtml:code> ze složky
					<xhtml:code>registers-directory</xhtml:code> (výstup <xhtml:code>bne:convert-wikidata-to-tei</xhtml:code>)
					a jejich seznamy (<xhtml:code>tei:listPerson</xhtml:code>, <xhtml:code>tei:listPlace</xhtml:code>,
					<xhtml:code>tei:listOrg</xhtml:code>) zkopíruje do <xhtml:code>tei:standOff</xhtml:code> textu TEI
					(<xhtml:code>tei-embed-registers.xsl</xhtml:code>). Texty jsou výsledky přenosů
					(<xhtml:code>bne:transfer/@result</xhtml:code>) v konfiguraci <xhtml:code>configuration</xhtml:code>;
					každý nový dokument se uloží vedle svého textu s příponou <xhtml:code>.full.xml</xhtml:code> (např.
					<xhtml:code>miscellanea-decas-ii-liber-i-00-19.full.xml</xhtml:code>).</xhtml:p>
			</xhtml:section>
		</p:documentation>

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

		<!-- configuration of the ranges and transfers (wikidata-insertion.xml) -->
		<p:option name="configuration" as="xs:string" required="true" />
		<!-- directory with the registers made by bne:convert-wikidata-to-tei -->
		<p:option name="registers-directory" as="xs:anyURI" required="true" />

		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="output-debug-path" select="if($debug) then $debug-path || '/embed-registers' else ()" />
		<p:variable name="registers-directory-uri" select="p:urify($registers-directory, $base-uri)" />

		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:load href="{$registers-directory-uri}/persons.xml" name="persons" />
		<p:load href="{$registers-directory-uri}/places.xml" name="places" />
		<p:load href="{$registers-directory-uri}/noble-houses.xml" name="noble-houses" />
		<p:load href="{$registers-directory-uri}/organizations.xml" name="organizations" />
		<p:wrap-sequence wrapper="bne:registers">
			<p:with-input pipe="result@persons result@places result@noble-houses result@organizations" />
		</p:wrap-sequence>
		<p:variable name="registers" select="/" />

		<p:load href="{p:urify($configuration, $base-uri)}" />
		<p:variable name="base" select="base-uri(/bne:ranges)" />

		<p:for-each>
			<p:with-input select="/bne:ranges/bne:transfer" />
			<p:variable name="text" select="resolve-uri(/bne:transfer/@result, $base)" />
			<p:variable name="full" select="replace($text, '\.xml$', '') || '.full.xml'" />
			<p:variable name="file-name" select="tokenize($full, '/')[last()]" />
			<p:load href="{$text}" message="embedding registers: {$text}" />
			<p:xslt>
				<p:with-input port="stylesheet" href="../xslt/wikidata/tei-embed-registers.xsl" />
				<p:with-option name="parameters" select="map {'registers' : $registers}" />
			</p:xslt>
			<xlog:store output-directory="{$output-debug-path}" file-name="{$file-name}" base-uri="{$base-uri}" debug="{$debug}" />
			<p:store href="{$full}" serialization="map {'indent' : true()}" />
			<p:identity>
				<p:with-input pipe="result-uri" />
			</p:identity>
		</p:for-each>

		<p:wrap-sequence wrapper="c:result" />

	</p:declare-step>


	<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
	<p:variable name="stage-list" as="xs:string*" select="tokenize($stages)" />
	<p:variable name="unknown-stages" as="xs:string*" select="$stage-list[not(. = ('download', 'convert', 'embed', 'merge'))]" />

	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
	<p:if test="exists($unknown-stages)" name="checking-stages">
		<p:error code="bne:unknown-stage">
			<p:with-input>
				<p:inline exclude-inline-prefixes="#all"><bne:error stages="{string-join($unknown-stages, ' ')}">
						<bne:message>Unknown stage(s) {string-join($unknown-stages, ', ')}; use download, convert, embed, merge.</bne:message>
					</bne:error></p:inline>
			</p:with-input>
		</p:error>
	</p:if>

	<p:choose name="download" depends="checking-stages">
		<p:when test="'download' = $stage-list">
			<p:output port="result" sequence="true" />
			<bne:download-wikidata input-directory="{$input-directory}" output-directory="{$output-directory}"
				base-uri="{$base-uri}">
				<p:with-option name="debug-path" select="$debug-path" />
			</bne:download-wikidata>
			<p:add-attribute attribute-name="stage" attribute-value="download" />
		</p:when>
		<p:otherwise>
			<p:output port="result" sequence="true" />
			<p:identity>
				<p:with-input><p:empty /></p:with-input>
			</p:identity>
		</p:otherwise>
	</p:choose>

	<!-- converts the records downloaded by the previous stage -->
	<p:choose name="convert" depends="checking-stages download">
		<p:when test="'convert' = $stage-list">
			<p:output port="result" sequence="true" />
			<bne:convert-wikidata-to-tei configuration="{$configuration}"
				input-directory="{$output-directory}/wikidata/xml"
				output-directory="{$output-directory}/wikidata/tei"
				base-uri="{$base-uri}">
				<p:with-option name="force-conversion" select="$force-conversion" />
				<p:with-option name="debug-path" select="$debug-path" />
			</bne:convert-wikidata-to-tei>
			<p:add-attribute attribute-name="stage" attribute-value="convert" />
		</p:when>
		<p:otherwise>
			<p:output port="result" sequence="true" />
			<p:identity>
				<p:with-input><p:empty /></p:with-input>
			</p:identity>
		</p:otherwise>
	</p:choose>

	<!-- Insertion of Wikidata identifiers into the edition (bne:insert-wikidata-to-edition) moved to
	     balbin-insert-wikidata.xpl, configured by ../data/wikidata-insertion.xml. -->

	<!-- embeds the registers built by the previous stage into the keyed texts (*.full.xml) -->
	<p:choose name="embed" depends="checking-stages convert">
		<p:when test="'embed' = $stage-list">
			<p:output port="result" sequence="true" />
			<bne:embed-registers configuration="{$configuration}"
				registers-directory="{$output-directory}/wikidata/tei"
				base-uri="{$base-uri}">
				<p:with-option name="debug-path" select="$debug-path" />
			</bne:embed-registers>
			<p:add-attribute attribute-name="stage" attribute-value="embed" />
		</p:when>
		<p:otherwise>
			<p:output port="result" sequence="true" />
			<p:identity>
				<p:with-input><p:empty /></p:with-input>
			</p:identity>
		</p:otherwise>
	</p:choose>

	<p:choose name="merge" depends="checking-stages">
		<p:when test="'merge' = $stage-list">
			<p:output port="result" sequence="true" />
			<bne:merge-openrefine-data input-directory-path="{$input-directory}"
				output-directory-path="{$output-directory}" base-uri="{$base-uri}">
				<p:with-option name="debug-path" select="$debug-path" />
			</bne:merge-openrefine-data>
			<p:wrap-sequence wrapper="c:result" />
			<p:add-attribute attribute-name="stage" attribute-value="merge" />
		</p:when>
		<p:otherwise>
			<p:output port="result" sequence="true" />
			<p:identity>
				<p:with-input><p:empty /></p:with-input>
			</p:identity>
		</p:otherwise>
	</p:choose>

	<p:wrap-sequence wrapper="c:result">
		<p:with-input pipe="result@download result@convert result@embed result@merge" />
	</p:wrap-sequence>

</p:declare-step>

