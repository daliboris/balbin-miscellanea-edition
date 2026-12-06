<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
	xmlns:fs="https://www.daliboris.cz/ns/file-system"
	xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
	xmlns:br="https://www.daliboris.cz/ns/xproc/balbin/resources"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	xmlns:tei = "http://www.tei-c.org/ns/1.0"
	
	version="3.0">
	
	<p:import href="../xproc/balbin-resources-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h1>Conversion of the lists of entities to TEI</xhtml:h1>
			<xhtml:p>Converts the tables of entities (TSV files <xhtml:code>osoby</xhtml:code>, <xhtml:code>mista</xhtml:code>,
				<xhtml:code>rody</xhtml:code> in <xhtml:code>input-directory</xhtml:code>) to TEI lists of persons, places
				and noble houses, adds the records from Wikidata to the entities with a Wikidata identifier
				(<xhtml:code>br:convert-to-tei</xhtml:code>) and returns them. The step
				<xhtml:code>br:rename-files</xhtml:code> (shortens the names of the exported files) is switched off with
				<xhtml:code>p:use-when</xhtml:code>.</xhtml:p>
			<xhtml:p>Run from the repository: <xhtml:code>src/scripts/resources.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Převod seznamů entit do TEI</xhtml:h1>
			<xhtml:p>Převede tabulky entit (soubory TSV <xhtml:code>osoby</xhtml:code>, <xhtml:code>mista</xhtml:code>,
				<xhtml:code>rody</xhtml:code> ve složce <xhtml:code>input-directory</xhtml:code>) na seznamy osob, míst a rodů
				v TEI, k entitám s identifikátorem z Wikidat doplní záznam z Wikidat
				(<xhtml:code>br:convert-to-tei</xhtml:code>) a vrátí je na výstupu. Krok
				<xhtml:code>br:rename-files</xhtml:code> (zkrácení názvů exportovaných souborů) je vypnutý pomocí
				<xhtml:code>p:use-when</xhtml:code>.</xhtml:p>
			<xhtml:p>Spuštění z repozitáře: <xhtml:code>src/scripts/resources.ps1</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>
	
	<!--
   >>>>>>>>>>>>>>>>>
   >> INPUT PORTS >>
   >>>>>>>>>>>>>>>>>
  -->
	<!--<p:input port="source" primary="true">
		<p:document href="." />
	</p:input>-->
	
	<!--
   <<<<<<<<<<<<<<<<<<
   << OUTPUT PORTS <<
   <<<<<<<<<<<<<<<<<<
  -->
	<p:output port="result" primary="true" serialization="map { 'indent' : true() }" />
	
	<!--
   +++++++++++++
   ++ OPTIONS ++
   +++++++++++++
  -->
	<p:option name="debug-path" as="xs:anyURI?" select="'../../../_/debug/resources'"  />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	<p:option name="input-directory" as="xs:anyURI" select="'../../../resources/data-to-import/2025-11-10'" />
	<p:option name="output-directory" as="xs:anyURI" select="'../../../resources/entities/tei'" />
	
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
	<br:rename-files p:use-when="false()" 
		input-directory="{$input-directory}" 
		debug-path="{$debug-path}" base-uri="{$base-uri}" />
	
	<br:convert-to-tei p:use-when="true()"
		input-directory="{$input-directory}" 
		output-directory="{$output-directory}" 
		debug-path="{$debug-path}" base-uri="{$base-uri}" />
</p:declare-step>
