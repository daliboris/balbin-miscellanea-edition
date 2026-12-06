<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xmt="https://www.example.com/ns/xproc/metodology"
	xmlns:dxd="https://www.daliboris.cz/ns/xproc/docx"
	xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:xf="https://www.example.com/ns/xproc/function"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	xmlns:c="http://www.w3.org/ns/xproc-step"
	version="3.0">
	
	<p:import href="../includes/docx-xpc-lib/src/xproc/docx-xpc-lib.xpl" />
	<p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />
	
	
	<!-- TODO: probably taken over from another project (namespace xmt of example.com) and not run for a long time: the default directories (../../../text/input/docx, ../../../_/output/docx) follow an older layout (now local/edition/text/input/docx), and p:store of file-details.xml fails without debug-path. Kept for now (2026-12-06); update the defaults or remove the pipeline. -->
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h1>Parts of DOCX documents</xhtml:h1>
			<xhtml:p>Diagnostic tool for the DOCX conversion: for each DOCX file of <xhtml:code>input-directory</xhtml:code> stores selected OOXML parts (document, styles, footnotes, comments) and the XML made by <xhtml:code>docx-xpc-lib</xhtml:code> with direct formatting, with and without cleaned markup, into <xhtml:code>{output-directory}/ooxml/{file}</xhtml:code>.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Části dokumentů DOCX</xhtml:h1>
			<xhtml:p>Diagnostický nástroj pro převod DOCX: pro každý soubor DOCX ze složky <xhtml:code>input-directory</xhtml:code> uloží vybrané části OOXML (dokument, styly, poznámky pod čarou, komentáře) a XML vytvořené knihovnou <xhtml:code>docx-xpc-lib</xhtml:code> s přímým formátováním, s vyčištěným značkováním i bez něj, do složky <xhtml:code>{output-directory}/ooxml/{soubor}</xhtml:code>.</xhtml:p>
		</xhtml:section>
	</p:documentation>
   
 
   
	<p:output port="result" primary="true" />
	
	<p:option name="debug-path" select="()" as="xs:string?" />
	
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	
	<p:option name="output-directory" as="xs:string" select="'../../../_/output/docx'" />
	<p:option name="input-directory" as="xs:string" select="'../../../text/input/docx'"  />

	<p:declare-step type="xmt:process-docx" name="processing-docx">

		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Process a DOCX document</xhtml:h2>
				<xhtml:p>Stores selected OOXML parts of the DOCX on the source port into <xhtml:code>{output-directory}/content</xhtml:code> and its XML with direct formatting, with and without cleaned markup, into <xhtml:code>{output-directory}/xml</xhtml:code>. The OOXML relations are switched off with <xhtml:code>use-when</xhtml:code>. Returns the source unchanged.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Zpracování dokumentu DOCX</xhtml:h2>
				<xhtml:p>Uloží vybrané části OOXML dokumentu DOCX ze vstupu do <xhtml:code>{output-directory}/content</xhtml:code> a jeho XML s přímým formátováním, s vyčištěným značkováním i bez něj, do <xhtml:code>{output-directory}/xml</xhtml:code>. Relace OOXML jsou vypnuté pomocí <xhtml:code>use-when</xhtml:code>. Na výstupu je nezměněný vstup.</xhtml:p>
			</xhtml:section>
		</p:documentation>

		
		<p:input port="source" primary="true" />
		<p:output port="result" primary="true" pipe="source@processing-docx" />
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="output-directory" as="xs:string" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
		
		<p:identity name="items">
			<p:with-input port="source">
				<items>
					<document>
						<item>document</item>
						<item>styles</item>
						<item>footnotes</item>
						<item>comments</item>						
					</document>
					<relations>
						<item>file</item>
						<item>document</item>
						<item>footnotes</item>
						<item>settings</item>
						<item>customXml</item>						
					</relations>
				</items>
			</p:with-input>
		</p:identity>
		
		<p:for-each>
			<p:with-input select="//document/item" pipe="result@items"/>
			<p:variable name="content" select="/*" as="xs:string" />
			<dxd:get-ooxml-content content="{$content}">
				<p:with-input port="source" pipe="source@processing-docx" />
			</dxd:get-ooxml-content>
			<p:store href="{$output-directory}/content/{$content}.xml" />
		</p:for-each>
		
		<p:for-each use-when="false()">
			<p:with-input select="//relations/item" pipe="result@items"/>
			<p:variable name="content" select="/*" as="xs:string" />
			<dxd:get-ooxml-relations content="{$content}">
				<p:with-input port="source" pipe="source@processing-docx" />
			</dxd:get-ooxml-relations>
			<p:store href="{$output-directory}/relations/{$content}.xml" />
		</p:for-each>
		
		<dxd:docx-to-xml keep-direct-formatting="true">
			<p:with-input port="source" pipe="source@processing-docx" />
		</dxd:docx-to-xml>
		
		<p:store href="{$output-directory}/xml/xml-dirrect-formatting.xml" />
		
		<dxd:docx-to-xml keep-direct-formatting="true" clean-markup="true">
			<p:with-input port="source" pipe="source@processing-docx" />
		</dxd:docx-to-xml>
		<p:store href="{$output-directory}/xml/xml-dirrect-formatting-clean-markup.xml" />
	</p:declare-step>

	<p:variable name="input-directory-uri" select="resolve-uri($input-directory, $base-uri)" />

	<p:group use-when="true()">
		<p:directory-list path="{$input-directory-uri}" />
		<dxfs:file-details />
		<p:store href="{$debug-path}/file-details.xml" />
		<p:for-each>
			<p:with-input select="//c:file" />
			<p:variable name="file" select="/c:file" />
			<p:load href="{$file/@full-path}" />
			<xmt:process-docx debug-path="{$debug-path}" base-uri="{$base-uri}" output-directory="{$output-directory}/ooxml/{$file/@stem}" />
		</p:for-each>
		<p:count />
	</p:group>

</p:declare-step>
