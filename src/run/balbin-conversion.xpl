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
 		<xhtml:h1></xhtml:h1>
 		<xhtml:p></xhtml:p>
 	</xhtml:section>
 	<xhtml:section xml:lang="cs">
 		<xhtml:h1>Transformace edice B. Balbína, Miscellanea</xhtml:h1>
 		<xhtml:p>Transformuje dokumenty DOCX uložené ve složce do zvolených formátů (TEI pro TEI Publisher a textová data pro Open Refine).</xhtml:p>
 	</xhtml:section>
 </p:documentation>
	
  <p:import href="../xproc/balbin-conversion-library.xpl" />
	<p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
	

	<p:input port="source" primary="true">
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Transfromovaný dokument DOCX</xhtml:h2>
				<xhtml:p>Dokument DOCX, který se má transformovat,</xhtml:p>
			</xhtml:section>
		</p:documentation>
<!--				<p:document href="../../../local/edition/text/input/docx/ALL_MM_II_1_2025_0616.docx" />-->
<!--				<p:document href="../../../local/edition/text/input/docx/ALL_nekorr_MM_II_1_kap_8-15_2026_opr_kap_8-10.docx" />-->
<!--  	<p:document href="../../../local/edition/text/input/docx/08-15_nekorr_MM_II_1_2025_listopad_2025.docx" />-->
<!--  	<p:document href="../../../local/edition/text/input/docx/ALL_nekorr_MM_II_1_kap_8-15_2026_opr_kap_08-10.docx" />-->
<!--  	<p:document href="../../../local/edition/text/input/docx/openrefine/08-15.docx" />-->
<!--		  	<p:document href="../../../local/edition/text/input/docx/openrefine/08-10.docx" />-->
<!--		<p:document href="../../../local/edition/text/input/docx/MM_II_1_kap_16-19_2026_0515_anotat_barvy.docx" />-->
<!--		<p:document href="../../../local/edition/text/input/docx/MM_II_1_kap_17-19_anot_barvy_new_2026_0529.docx" />-->
	 <p:document href="../../../local/edition/text/input/docx/MM_II_00-19_po_korr_2026_1106.docx" />
  </p:input>
	
	<p:output port="result" primary="true"/>
	
	<p:option name="debug-path" select="'../../_/debug'" as="xs:string?" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
	
	<p:option name="web-app-url" as="xs:anyURI?" select="'https://balbin.nacr.cz/exist/apps/balbin'"/>
	
	
	<!-- INNER PIPELINE -->
	<p:declare-step type="bcl:convert-directory">
		
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Transformace složky</xhtml:h2>
				<xhtml:p>Transformuje dokumenty DOCX ze vstupní složky do zvolených formátů, které ukládá ve výstupní složce.</xhtml:p>
				<xhtml:p>Název souboru ve vstupní složce (<xhtml:code>input-directory</xhtml:code>) musí odpovídat zadanému filtru (<xhtml:code>file-filter</xhtml:code>).</xhtml:p>
				<xhtml:p>Zvolený typ výstupu (<xhtml:code>target-format</xhtml:code> se uloží do zvolené složky (<xhtml:code>output-directory</xhtml:code>).</xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!-- OUTPUT PORTS -->
		<p:output port="result" primary="true" />
		
		<!-- OPTIONS -->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		<p:option name="input-directory" as="xs:string" required="true" />		
		<p:option name="output-directory" as="xs:string" required="true" />	
		<p:option name="reusult-file-name" as="xs:string?" required="true" />		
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
			<xlog:store output-directory="{$output-directory}/tei" base-uri="{$base-uri}" file-name="{$reusult-file-name}" debug="{exists($output-directory)}"/>	
		</p:if>
		
		
		<bcl:change-format 
			output-directory="{$output-directory}" 
			chapters="{$chapters}" id="{$id}" 
			file-name="{$reusult-file-name}"
			web-app-url="{$web-app-url}"
			debug-path="{$debug-path}" 
			base-uri="{$base-uri}" 
			>
			<p:with-option name="target-format" select="$target-format" />
		</bcl:change-format>
		
		<p:count />
		
	</p:declare-step>
	
	<!-- INNER PIPELINE -->
	<p:declare-step type="bcl:convert-source">
		
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Transformace dokumentu</xhtml:h2>
				<xhtml:p>Transformuje dokument DOCX do formátu TEI. Výsleke ukládá ve výstupní složce (<xhtml:code>output-directory</xhtml:code>).</xhtml:p>
				<xhtml:p></xhtml:p>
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
	
<!-- MM_II_0-19_po_korr_2026_1106 -->
	<p:variable name="input-file-name" select="base-uri(/)" />
	<p:variable name="key" select="if(contains($input-file-name, '8-10')) 
				then '08-10' 
		else if(contains($input-file-name, '08-15')) 
				then '08-15' 
		else if(contains($input-file-name, '00-19')) 
				then '00-19' 
		else if(contains($input-file-name, '16-19')) 
				then '16-19' 
				else if(contains($input-file-name, '17-19')) 
				then '17-19' 
		else '00-07'" />
	<p:variable name="params" select="map {'08-10': 
			map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-08-10.xml',
			'input-file-filter' : '08-10.*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-08-10',
			'subtitle' : 'Kapitoly VIII až X',
			'starting-chapter' : 8
			},
			'08-15' : map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-08-15.xml',
			'input-file-filter' : '^.*08-15(_.)?[^%\s]*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-08-15',
			'subtitle' : 'Kapitoly VIII až XV',
			'starting-chapter' : 8
			},
			'17-19' : map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-17-19.xml',
			'input-file-filter' : '^.*17-19(_.)?[^%\s]*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-17-19',
			'subtitle' : 'Kapitoly XVII až XIX',
			'starting-chapter' : 17
			},
			'16-19' : map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-16-19.xml',
			'input-file-filter' : '^.*16-19(_.)?[^%\s]*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-16-19',
			'subtitle' : 'Kapitoly XVI až XIX',
			'starting-chapter' : 16
			},
			'00-07' : map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-00-07.xml',
			'input-file-filter' : '^ALL_\.*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-00-07',
			'subtitle' : 'Kapitoly I až VII',
			'starting-chapter' : 0
			},
			'00-19' : map {
			'output-file-name' : 'miscellanea-decas-ii-liber-i-00-19.xml',
			'input-file-filter' : '^.*00-19(_.)?[^%\s]*\.*',
			'id' : 'miscellanea-decas-ii-liber-i-00-19',
			'subtitle' : 'Předmluva, kapitoly I až XIX',
			'starting-chapter' : 0
			}
		}" />

	<bcl:convert-source output-directory="../../_/debug"  p:use-when="false()" />
	
	<bcl:convert-directory p:use-when="false()" 
		file-filter="^ALL_\.*\.*"
		input-directory="../../../local/edition/text/input/docx" 
		output-directory="../../../local/edition/text/output"
		reusult-file-name="miscellanea-decas-ii-liber-i-00-07.xml"
		web-app-url="{$web-app-url}"
		debug-path="{$debug-path}" base-uri="{$base-uri}">
		<p:with-option name="target-format" select="('tei-publisher', 'jinn-tap', 'open-refine')"></p:with-option>
	</bcl:convert-directory>
	
	<bcl:convert-directory p:use-when="false()" 
		file-filter="^\d+-\d+_.[^%\s]*\.*"
		input-directory="../../../local/edition/text/input/docx" 
		output-directory="../../../local/edition/text/output"
		reusult-file-name="miscellanea-decas-ii-liber-i-08-15.xml"
		web-app-url="{$web-app-url}"
		debug-path="{$debug-path}" base-uri="{$base-uri}">
		<p:with-option name="target-format" select="('tei-publisher', 'jinn-tap', 'open-refine')"></p:with-option>
	</bcl:convert-directory>
	
	<p:identity message="{$key}&#xa;{$params($key)?id}&#xa;{$params($key)?input-file-filter}&#xa;{$params($key)?output-file-name}&#xa;{$params($key)?subtitle}" />
	
	<bcl:convert-directory p:use-when="true()" 
		file-filter="{$params($key)?input-file-filter}"
		input-directory="../../../local/edition/text/input/docx" 
		output-directory="../../../local/edition/text/output"
		reusult-file-name="{$params($key)?output-file-name}"
		id="{$params($key)?id}" chapters="{$key}"
		starting-chapter="{$params($key)?starting-chapter}"
		subtitle="{$params($key)?subtitle}"
		web-app-url="{$web-app-url}"
		debug-path="{$debug-path}" base-uri="{$base-uri}">
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h3></xhtml:h3>
				<xhtml:p></xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h3>Transformace dokumentů ve složce</xhtml:h3>
				<xhtml:p>Na základě vstupního dokumentu určí vstupní filtr pro vstupné složku a výstupní jméno souboru.</xhtml:p>
				<xhtml:p>Výstup transformuje do formátu TEI a textových souborů pro Open Refine.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		<p:with-option name="target-format" select="('tei-publisher', 'jinn-tap', 'open-refine')" />
	</bcl:convert-directory>
</p:declare-step>
