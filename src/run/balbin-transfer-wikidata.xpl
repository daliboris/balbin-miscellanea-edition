<p:declare-step
	xmlns:p="http://www.w3.org/ns/xproc"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:bne="https://www.daliboris.cz/ns/xproc/balbin/named-entities"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0">

	<p:import href="../xproc/balbin-wikidata-xpc-lib.xpl" />

	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h2>Transfer Wikidata keys into a newer version of the edition</xhtml:h2>
			<xhtml:p>For every transfer described in the configuration on the source port
				(<xhtml:code>bne:transfer</xhtml:code> in <xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) builds a
				conversion table of entity IDs from each keyed source file (the output of
				<xhtml:code>balbin-insert-wikidata.xpl</xhtml:code> for a range, or any keyed TEI file) to the target TEI
				file (<xhtml:code>bne:map-entity-ids</xhtml:code>), stores the tables, inserts the keys into the target
				(<xhtml:code>bne:insert-keys-from-maps</xhtml:code>) and stores the result and a report. The result port
				lists the summaries.</xhtml:p>
			<xhtml:p>Run from <xhtml:code>src/run</xhtml:code>: <xhtml:code>Morgana balbin-transfer-wikidata.xpl</xhtml:code>
				or <xhtml:code>transfer-wikidata.ps1</xhtml:code>; run <xhtml:code>balbin-insert-wikidata.xpl</xhtml:code>
				first when the exports changed.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h2>Přenos klíčů z Wikidat do novější verze edice</xhtml:h2>
			<xhtml:p>Pro každý přenos popsaný v konfiguraci na vstupu (<xhtml:code>bne:transfer</xhtml:code>
				v <xhtml:code>src/data/wikidata-insertion.xml</xhtml:code>) vytvoří převodní tabulku identifikátorů entit
				z každého zdrojového souboru s klíči (výstup <xhtml:code>balbin-insert-wikidata.xpl</xhtml:code> pro
				rozsah nebo jakýkoli soubor TEI s klíči) do cílového souboru TEI (<xhtml:code>bne:map-entity-ids</xhtml:code>),
				uloží tabulky, vloží klíče do cíle (<xhtml:code>bne:insert-keys-from-maps</xhtml:code>) a uloží výsledek
				a report. Na výstupu jsou souhrny.</xhtml:p>
			<xhtml:p>Spuštění ze složky <xhtml:code>src/run</xhtml:code>: <xhtml:code>Morgana balbin-transfer-wikidata.xpl</xhtml:code>
				nebo <xhtml:code>transfer-wikidata.ps1</xhtml:code>; pokud se změnily exporty, nejprve spustit
				<xhtml:code>balbin-insert-wikidata.xpl</xhtml:code>.</xhtml:p>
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
	<!-- space-separated ids of the transfers to run; empty = all transfers of the configuration -->
	<p:option name="transfers" as="xs:string" select="''" />

	<!--
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
   ÷÷ VARIABLES ÷÷
   ÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
  -->
	<p:variable name="selected" as="xs:string*" select="tokenize($transfers)" />
	<p:variable name="config" select="/bne:ranges" />
	<p:variable name="base" select="base-uri(/bne:ranges)" />
	<p:variable name="reports-directory" select="resolve-uri(/bne:ranges/@reports-directory, $base)" />
	<p:variable name="maps-directory" select="resolve-uri(/bne:ranges/@maps-directory, $base)" />

	<!--
   *******************
   ** PIPELINE BODY **
   *******************
  -->
	<p:for-each>
		<p:with-input select="/bne:ranges/bne:transfer[empty($selected) or @id = $selected]" />
		<p:variable name="transfer" select="/bne:transfer" />
		<p:variable name="target" select="resolve-uri($transfer/@target, $base)" />
		<p:variable name="result" select="resolve-uri($transfer/@result, $base)" />
		<p:variable name="report" select="$reports-directory || $transfer/@id || '.report.xml'" />

		<p:load href="{$target}" name="target" message="transfer {$transfer/@id}: {$target}" />

		<p:for-each name="maps">
			<p:with-input select="$transfer/bne:source" />
			<p:output port="result" pipe="result@map" />
			<p:variable name="source-element" select="/bne:source" />
			<p:variable name="source-id" select="string(($source-element/@id, $source-element/@range)[1])" />
			<p:variable name="source" select="if ($source-element/@file)
				then resolve-uri($source-element/@file, $base)
				else resolve-uri($config/bne:range[@id = $source-element/@range]/@target, $base)" />
			<p:load href="{$source}" />
			<bne:map-entity-ids name="map" base-uri="{$base-uri}">
				<p:with-input port="target" pipe="result@target" />
			</bne:map-entity-ids>
			<p:store href="{$maps-directory}{$source-id}-to-{$transfer/@id}.xml" serialization="map {'indent' : true()}" />
			<p:variable name="summary" select="/bne:id-map/bne:summary" pipe="result@map" />
			<p:identity message="   {$source-id}: {$summary/@keyed-mapped} of {$summary/@keyed} keyed entities mapped ({$summary/@mapped} of {$summary/@entities} entities)" />
		</p:for-each>

		<bne:insert-keys-from-maps name="inserting" base-uri="{$base-uri}">
			<p:with-input port="source" pipe="result@target" />
			<p:with-input port="maps" pipe="result@maps" />
		</bne:insert-keys-from-maps>
		<p:store href="{$result}" serialization="map {'indent' : true()}" />

		<p:store href="{$report}" serialization="map {'indent' : true()}">
			<p:with-input pipe="report@inserting" />
		</p:store>

		<p:variable name="summary" select="/bne:report/bne:summary" pipe="report@inserting" />
		<p:identity message="transfer {$transfer/@id}: {$summary/@elements-keyed} elements keyed, {$summary/@keyed-unmatched} keyed entities not mapped, {$summary/@conflicts} conflicts">
			<p:with-input select="/bne:report/bne:summary" pipe="report@inserting" />
		</p:identity>
		<p:add-attribute attribute-name="transfer" attribute-value="{$transfer/@id}" />
		<p:add-attribute attribute-name="result" attribute-value="{$result}" />
		<p:add-attribute attribute-name="report" attribute-value="{$report}" />
	</p:for-each>

	<p:wrap-sequence wrapper="c:result" />

</p:declare-step>
