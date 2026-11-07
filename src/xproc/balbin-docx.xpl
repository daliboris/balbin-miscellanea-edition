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
	
	
	<p:documentation>
		<xhtml:section>
			<xhtml:h2></xhtml:h2>
			<xhtml:p></xhtml:p>
		</xhtml:section>
	</p:documentation>
   
 
   
	<p:output port="result" primary="true" />
	
	<p:option name="debug-path" select="()" as="xs:string?" />
	
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()" />
	
	<p:option name="output-directory" as="xs:string" select="'../../../_/output/docx'" />
	<p:option name="input-directory" as="xs:string" select="'../../../text/input/docx'"  />

	<p:declare-step type="xmt:process-docx" name="processing-docx">
		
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
