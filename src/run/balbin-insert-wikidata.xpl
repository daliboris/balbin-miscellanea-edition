<p:declare-step
	xmlns:p="http://www.w3.org/ns/xproc"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	name="inserting-wikidata"
	version="3.0">

	<p:import href="../xproc/balbin-wikidata-xpc-lib.xpl" />

	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h2>Insert Wikidata identifiers into the edition by ranges of chapters</xhtml:h2>
			<xhtml:p>Collects the rows of the OpenRefine exports of all ranges of chapters described in the configuration
				on the source port (<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) and assigns them keys
				(<xhtml:code>bne:collect-open-refine-items</xhtml:code>): <xhtml:code>wikidata-Q…</xhtml:code>, or a local
				key <xhtml:code>balbin-&lt;type&gt;-&lt;slug&gt;</xhtml:code> for rows without a
				<xhtml:code>WikidataID</xhtml:code>; the table is stored as
				<xhtml:code>{reports-directory}/open-refine-items.xml</xhtml:code>. Then for every selected range loads
				the TEI file the annotation was made from, inserts the keys of the range as <xhtml:code>@key</xhtml:code>
				(<xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>), stores the result and a report of the
				matching. The result port lists the summaries of all processed ranges.</xhtml:p>
			<xhtml:p>Adding a range of chapters means adding a <xhtml:code>bne:range</xhtml:code> to the configuration.
				Run from <xhtml:code>src/run</xhtml:code>: <xhtml:code>Morgana balbin-insert-wikidata.xpl</xhtml:code>
				(all ranges) or <xhtml:code>Morgana balbin-insert-wikidata.xpl "-option:ranges=16-19 17-19"</xhtml:code>,
				or use <xhtml:code>insert-wikidata.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Vložení identifikátorů z Wikidat do edice po rozsazích kapitol</xhtml:h2>
			<xhtml:p>Shromáždí řádky exportů OpenRefine všech rozsahů kapitol popsaných v konfiguraci na vstupu
				(<xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) a přiřadí jim klíče
				(<xhtml:code>bne:collect-open-refine-items</xhtml:code>): <xhtml:code>wikidata-Q…</xhtml:code>, nebo lokální
				klíč <xhtml:code>balbin-&lt;typ&gt;-&lt;slug&gt;</xhtml:code> u řádků bez <xhtml:code>WikidataID</xhtml:code>;
				tabulka se uloží jako <xhtml:code>{reports-directory}/open-refine-items.xml</xhtml:code>. Potom pro každý
				vybraný rozsah načte soubor TEI, nad nímž anotace vznikla, vloží do něj klíče daného rozsahu jako
				<xhtml:code>@key</xhtml:code> (<xhtml:code>bne:insert-wikidata-to-edition</xhtml:code>) a uloží výsledek
				a report o párování. Na výstupu jsou souhrny všech zpracovaných rozsahů.</xhtml:p>
			<xhtml:p>Nový rozsah kapitol se přidá novým prvkem <xhtml:code>bne:range</xhtml:code> v konfiguraci.
				Spuštění ze složky <xhtml:code>src/run</xhtml:code>: <xhtml:code>Morgana balbin-insert-wikidata.xpl</xhtml:code>
				(všechny rozsahy) nebo <xhtml:code>Morgana balbin-insert-wikidata.xpl "-option:ranges=16-19 17-19"</xhtml:code>,
				případně skript <xhtml:code>insert-wikidata.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>

	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
	<p:input port="source" primary="true">
		<p:document href="../data/wikidata-insertion.xml" />
	</p:input>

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
	<p:option name="debug-path" as="xs:string?" select="()" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	<!-- space-separated ids of the ranges to process; empty = all ranges of the configuration -->
	<p:option name="ranges" as="xs:string" select="''" />

	<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
	<p:variable name="selected-ranges" as="xs:string*" select="tokenize($ranges)" />
	<p:variable name="base" select="base-uri(/bne:ranges)" />
	<p:variable name="reports-directory" select="resolve-uri(/bne:ranges/@reports-directory, $base)" />

	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
	<!-- keys are assigned over all ranges, also when only some of them are processed -->
	<bne:collect-open-refine-items name="items" base-uri="{$base-uri}">
		<p:with-option name="debug-path" select="$debug-path" />
	</bne:collect-open-refine-items>
	<p:store href="{$reports-directory}open-refine-items.xml" serialization="map {'indent' : true()}" />

	<p:for-each>
		<p:with-input select="/bne:ranges/bne:range[empty($selected-ranges) or @id = $selected-ranges]"
			pipe="source@inserting-wikidata" />
		<p:variable name="range" select="/bne:range" />
		<p:variable name="source" select="resolve-uri($range/@source, $base)" />
		<p:variable name="target" select="resolve-uri($range/@target, $base)" />
		<p:variable name="report" select="$reports-directory || $range/@id || '.report.xml'" />

		<p:load href="{$source}" message="range {$range/@id}: {$source}" />
		<bne:insert-wikidata-to-edition name="inserting" base-uri="{$base-uri}">
			<p:with-input port="items" pipe="result@items" />
			<p:with-option name="range" select="string($range/@id)" />
			<p:with-option name="debug-path" select="if (exists($debug-path)) then $debug-path || '/' || $range/@id else ()" />
		</bne:insert-wikidata-to-edition>
		<p:store href="{$target}" serialization="map {'indent' : true()}" />

		<p:store href="{$report}" serialization="map {'indent' : true()}">
			<p:with-input pipe="report@inserting" />
		</p:store>

		<p:variable name="summary" select="/bne:report/bne:summary" pipe="report@inserting" />
		<p:identity message="range {$range/@id}: {$summary/@matched} of {$summary/@unique-items} rows matched ({$summary/@matched-local} with a local key), not found {$summary/@not-found}, ambiguous {$summary/@ambiguous}, conflicts {$summary/@conflicts}">
			<p:with-input select="/bne:report/bne:summary" pipe="report@inserting" />
		</p:identity>
		<p:add-attribute attribute-name="range" attribute-value="{$range/@id}" />
		<p:add-attribute attribute-name="target" attribute-value="{$target}" />
		<p:add-attribute attribute-name="report" attribute-value="{$report}" />
	</p:for-each>

	<p:wrap-sequence wrapper="c:result" />

</p:declare-step>
