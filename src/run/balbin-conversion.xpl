<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
	xmlns:bcl="https://www.daliboris.cz/ns/xproc/balbin/conversion"
	xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
	xmlns:fs="https://www.daliboris.cz/ns/file-system"
	xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:tei = "http://www.tei-c.org/ns/1.0"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0">

	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h1>Conversion of the edition of B. Balbín, Miscellanea</xhtml:h1>
			<xhtml:p>Converts the translation DOCX files of one range of chapters to the selected formats (TEI for TEI
				Publisher, TEI for JinnTap, data for OpenRefine, data for annotation).</xhtml:p>
			<xhtml:p>The ranges of chapters are described in the configuration on the source port
				(<xhtml:code>src/data/conversion.xml</xhtml:code>): the directory with the DOCX files, the filter
				selecting the files of the range, the output directory and file name, the id and the subtitle of the
				merged document and the number of the first chapter. The option <xhtml:code>range</xhtml:code> selects
				the range; a new range of chapters is added to the configuration, not to the pipeline.</xhtml:p>
			<xhtml:p>Run from the repository: <xhtml:code>src/scripts/conversion.ps1 -Range 00-19</xhtml:code>, or
				<xhtml:code>Morgana -config=src/run/config.xml src/run/balbin-conversion.xpl -option:range=00-19</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Transformace edice B. Balbína, Miscellanea</xhtml:h1>
			<xhtml:p>Transformuje dokumenty DOCX s překladem jednoho rozsahu kapitol do zvolených formátů (TEI pro
				TEI Publisher, TEI pro JinnTap, data pro OpenRefine, data pro anotaci).</xhtml:p>
			<xhtml:p>Rozsahy kapitol popisuje konfigurace na vstupu (<xhtml:code>src/data/conversion.xml</xhtml:code>):
				složka s dokumenty DOCX, filtr vybírající soubory rozsahu, výstupní složka a název souboru, identifikátor
				a podtitul sloučeného dokumentu a číslo první kapitoly. Rozsah se vybírá volbou
				<xhtml:code>range</xhtml:code>; nový rozsah kapitol se přidává do konfigurace, ne do pipeliny.</xhtml:p>
			<xhtml:p>Spuštění z repozitáře: <xhtml:code>src/scripts/conversion.ps1 -Range 00-19</xhtml:code>, nebo
				<xhtml:code>Morgana -config=src/run/config.xml src/run/balbin-conversion.xpl -option:range=00-19</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>

  <p:import href="../xproc/balbin-conversion-xpc-lib.xpl" />
	<p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />


	<p:input port="source" primary="true">
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Configuration of the ranges of chapters</xhtml:h2>
				<xhtml:p>Document <xhtml:code>bcl:conversion</xhtml:code> with the input and output directories and one
					<xhtml:code>bcl:range</xhtml:code> per range of chapters; the paths are relative to its
					<xhtml:code>xml:base</xhtml:code>.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Konfigurace rozsahů kapitol</xhtml:h2>
				<xhtml:p>Dokument <xhtml:code>bcl:conversion</xhtml:code> se vstupní a výstupní složkou a jedním prvkem
					<xhtml:code>bcl:range</xhtml:code> pro každý rozsah kapitol; cesty jsou relativní k jeho
					<xhtml:code>xml:base</xhtml:code>.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		<p:document href="../data/conversion.xml" />
	</p:input>

	<p:output port="result" primary="true"/>

	<p:option name="debug-path" select="'../../_/debug'" as="xs:string?" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

	<p:option name="web-app-url" as="xs:anyURI?" select="'https://balbin.nacr.cz/exist/apps/balbin'"/>
	<!-- id of the range of chapters in the configuration (bcl:range/@id) -->
	<p:option name="range" as="xs:string" select="'00-19'" />
	<p:option name="target-format" as="xs:string*" select="('tei-publisher', 'jinn-tap', 'open-refine')"
		values="('tei-publisher', 'annotation', 'jinn-tap', 'open-refine')" />
	<!-- directories overriding those of the configuration; relative paths are relative to this pipeline -->
	<p:option name="input-directory" as="xs:string?" select="()" />
	<p:option name="output-directory" as="xs:string?" select="()" />


	<!-- INNER PIPELINE -->
	<p:declare-step type="bcl:convert-directory">

		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Conversion of a directory</xhtml:h2>
				<xhtml:p>Converts the DOCX files of the input directory to the selected formats and stores them in the
					output directory.</xhtml:p>
				<xhtml:p>The name of a file in the input directory (<xhtml:code>input-directory</xhtml:code>) must match
					the filter (<xhtml:code>file-filter</xhtml:code>). Each file is converted to TEI separately, then the
					files are merged into one document with the facsimiles (<xhtml:code>src/data/facsimiles.xml</xhtml:code>).</xhtml:p>
				<xhtml:p>The selected formats (<xhtml:code>target-format</xhtml:code>) are stored in subdirectories of the
					output directory (<xhtml:code>output-directory</xhtml:code>) under the name
					<xhtml:code>result-file-name</xhtml:code>.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Transformace složky</xhtml:h2>
				<xhtml:p>Transformuje dokumenty DOCX ze vstupní složky do zvolených formátů, které ukládá ve výstupní složce.</xhtml:p>
				<xhtml:p>Název souboru ve vstupní složce (<xhtml:code>input-directory</xhtml:code>) musí odpovídat zadanému
					filtru (<xhtml:code>file-filter</xhtml:code>). Každý soubor se převede do TEI zvlášť, potom se soubory
					sloučí do jednoho dokumentu s faksimilemi (<xhtml:code>src/data/facsimiles.xml</xhtml:code>).</xhtml:p>
				<xhtml:p>Zvolené formáty (<xhtml:code>target-format</xhtml:code>) se uloží do podsložek výstupní složky
					(<xhtml:code>output-directory</xhtml:code>) pod názvem <xhtml:code>result-file-name</xhtml:code>.</xhtml:p>
			</xhtml:section>
		</p:documentation>

		<!-- OUTPUT PORTS -->
		<p:output port="result" primary="true" />

		<!-- OPTIONS -->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		<p:option name="input-directory" as="xs:string" required="true" />
		<p:option name="output-directory" as="xs:string" required="true" />
		<p:option name="result-file-name" as="xs:string?" required="true" />
		<p:option name="web-app-url" as="xs:anyURI?" select="()"/>
		<p:option name="file-filter" as="xs:string?" select="()" />
		<p:option name="starting-chapter" as="xs:integer" select="0" />
		<p:option name="target-format" as="xs:string*" select="('tei-publisher', 'annotation', 'jinn-tap', 'open-refine')" values="('tei-publisher', 'annotation', 'jinn-tap', 'open-refine')" />

		<p:option name="id" as="xs:string" required="true" />
		<p:option name="chapters" as="xs:string" required="true" />
		<p:option name="subtitle" as="xs:string" required="true" />

		<!-- VARIABLES -->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
		<p:variable name="input-directory-uri" select="resolve-uri($input-directory, $base-uri)" />
		<p:variable name="output-directory-uri" select="resolve-uri($output-directory, $base-uri)" />

		<p:directory-list path="{$input-directory-uri}" include-filter="{$file-filter}" />
		<xlog:store output-directory="{$debug-path-uri}/convert-directory" step="1" file-name="directory-list.xml" debug="{$debug}" />
		<dxfs:file-details />
		<xlog:store output-directory="{$debug-path-uri}/convert-directory" step="2" file-name="directory-list.xml" debug="{$debug}"/>

		<p:for-each>
			<p:with-input select="//c:file"/>
			<p:variable name="file" select="/c:file" />

			<p:load href="{$file/@full-path}" />

			<bcl:docx-to-xml debug-path="{$debug-path}" base-uri="{$base-uri}" />
			<xlog:store output-directory="{$debug-path-uri}/{$file/@stem}/ooxml" file-name="{$file/@stem}.xml" debug="{$debug}"/>
		 <p:store href="{replace(base-uri(/), '(^.*)(/.[^/]*\.*)', '$1')}{$file/@stem}.xml" />

		 <p:identity message="   |:- after bcl:docx-to-xml: {base-uri(/)}  -:|" />

			<p:identity message="...translation: {$debug-path || '/' || $file/@stem}" />
			<bcl:translation-xml-to-tei starting-chapter="{$starting-chapter}" debug-path="{if(empty($debug-path)) then $debug-path else $debug-path || '/' || $file/@stem}" base-uri="{$base-uri}" />
			<xlog:store output-directory="{$debug-path-uri}/{$file/@stem}/tei" file-name="{$file/@stem}.xml" debug="{$debug}"/>

			<xlog:store output-directory="{$output-directory-uri}" file-name="{$file/@stem}.xml" debug="true"/>
		</p:for-each>

		<bcl:merge-chapters id="{$id}"
			subtitle="{$subtitle}"
			debug-path="{$debug-path}" base-uri="{$base-uri}">
			<p:with-input port="facsimiles" href="../data/facsimiles.xml" />
		</bcl:merge-chapters>

		<p:xslt>
			<p:with-input port="stylesheet" href="../xslt/common/remove-all-namespaces.xsl" />
		</p:xslt>

		<p:if test="empty($target-format) or $target-format = ('tei-publisher')">
			<xlog:store output-directory="{$output-directory}/tei" base-uri="{$base-uri}" file-name="{$result-file-name}" debug="{exists($output-directory)}"/>
		</p:if>


		<bcl:change-format
			output-directory="{$output-directory}"
			chapters="{$chapters}" id="{$id}"
			file-name="{$result-file-name}"
			web-app-url="{$web-app-url}"
			debug-path="{$debug-path}"
			base-uri="{$base-uri}"
			>
			<p:with-option name="target-format" select="$target-format" />
		</bcl:change-format>

		<p:count />

	</p:declare-step>

	<!-- INNER PIPELINE -->
	<!-- TODO: not called anywhere and not runnable: the alternative branch calls bcl:zibrt-xml-to-tei, which is
		declared neither here nor in the libraries (probably taken over from another project). Kept for now
		(2026-12-06); remove it, or move it to the library, when it is clear whether converting a single DOCX
		is still needed. -->
	<p:declare-step type="bcl:convert-source">

		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Conversion of a document</xhtml:h2>
				<xhtml:p>Converts one DOCX document to TEI. Stores the intermediate XML and the TEI result in a
					subdirectory of the output directory (<xhtml:code>output-directory</xhtml:code>) named after the
					document.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Transformace dokumentu</xhtml:h2>
				<xhtml:p>Transformuje jeden dokument DOCX do formátu TEI. Mezivýsledek v XML i výsledek v TEI ukládá do
					podsložky výstupní složky (<xhtml:code>output-directory</xhtml:code>) pojmenované podle dokumentu.</xhtml:p>
			</xhtml:section>
		</p:documentation>

		<p:input port="source" primary="true" />

		<p:output port="result" primary="true"/>

		<!-- OPTIONS -->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>

		<p:option name="output-directory" as="xs:string" required="true" />

		<!-- VARIABLES -->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />

		<p:variable name="full-name" select="p:document-property(., 'base-uri')" />
		<p:variable name="doc-name" select="tokenize(tokenize($full-name, '/')[last()], '\.')[position() lt last()] => string-join('.')" />
		<p:variable name="output-directory-uri" select="resolve-uri($output-directory, $base-uri)" />

		<bcl:docx-to-xml />


		<p:store href="{$output-directory-uri}/{$doc-name}/{$doc-name}.xml" message="Storing to {$output-directory}/{$doc-name}/{$doc-name}.xml" />

		<p:group use-when="false()">
			<bcl:zibrt-xml-to-tei />
			<p:store href="{$output-directory-uri}/{$doc-name}/TEI-{$doc-name}.xml" message="Storing to {$output-directory}/{$doc-name}/TEI-{$doc-name}.xml" />
		</p:group>

		<p:group use-when="true()">
			<bcl:translation-xml-to-tei />
			<p:store href="{$output-directory-uri}/{$doc-name}/TEI-{$doc-name}.xml" message="Storing to {$output-directory}/{$doc-name}/TEI-{$doc-name}.xml" />
		</p:group>

	</p:declare-step>

	<!-- VARIABLES -->
	<!-- the paths of the configuration are relative to its xml:base -->
	<p:variable name="configuration-base" select="base-uri(/bcl:conversion)" />
	<p:variable name="configuration-file" select="p:document-property(/, 'base-uri')" />
	<p:variable name="known-ranges" select="string-join(/bcl:conversion/bcl:range/@id, ', ')" />
	<p:variable name="settings" select="/bcl:conversion/bcl:range[@id = $range]" />
	<!-- absolute URIs without a trailing slash, as the steps append '/tei' etc. -->
	<p:variable name="input-directory-uri" select="replace(
		if ($input-directory || '' ne '')
		then resolve-uri($input-directory, $base-uri)
		else resolve-uri(/bcl:conversion/@input-directory, $configuration-base), '/$', '')" />
	<p:variable name="output-directory-uri" select="replace(
		if ($output-directory || '' ne '')
		then resolve-uri($output-directory, $base-uri)
		else resolve-uri(/bcl:conversion/@output-directory, $configuration-base), '/$', '')" />

	<p:if test="empty($settings)">
		<p:error code="bcl:unknown-range">
			<p:with-input>
				<p:inline exclude-inline-prefixes="#all"><bcl:error range="{$range}" configuration="{$configuration-file}">
						<bcl:message>Range {$range} not found in {$configuration-file}; known ranges: {$known-ranges}.</bcl:message>
					</bcl:error></p:inline>
			</p:with-input>
		</p:error>
	</p:if>

	<p:identity message="range {$range}: {$settings/@document-id}, files {$settings/@file-filter} in {$input-directory-uri} -> {$output-directory-uri}/*/{$settings/@output-file-name}" />

	<bcl:convert-directory
		file-filter="{$settings/@file-filter}"
		input-directory="{$input-directory-uri}"
		output-directory="{$output-directory-uri}"
		result-file-name="{$settings/@output-file-name}"
		id="{$settings/@document-id}" chapters="{$range}"
		starting-chapter="{$settings/@starting-chapter}"
		subtitle="{$settings/@subtitle}"
		web-app-url="{$web-app-url}"
		debug-path="{$debug-path}" base-uri="{$base-uri}">
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h3>Conversion of the documents of the range</xhtml:h3>
				<xhtml:p>Converts the DOCX files of the selected range of chapters to the selected formats.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h3>Transformace dokumentů rozsahu</xhtml:h3>
				<xhtml:p>Transformuje dokumenty DOCX zvoleného rozsahu kapitol do zvolených formátů.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		<p:with-option name="target-format" select="$target-format" />
	</bcl:convert-directory>
</p:declare-step>
