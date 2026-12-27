"""Dependency-free, deliberately fictitious one-page AcroForm template + filled PDF.
Never represents an original authority form or renders a real signature.
"""
def esc(s):
    return str(s).encode("cp1252",errors="strict").replace(b"\\",b"\\\\").replace(b"(",b"\\(").replace(b")",b"\\)").replace(b"\r",b" ").replace(b"\n",b" ")

def render(title, mapping, values, marker=None):
    # Mapping is a DB-owned list (field_code,pdf_field_name,label, data_key).
    # All fields have a real PDF widget, /V and a visible appearance stream.
    objs = []
    def obj(content):
        objs.append(content if isinstance(content,bytes) else content.encode("ascii"))
        return len(objs)
    def stream(data, extra=b""):
        return b"<< /Length "+str(len(data)).encode()+b" "+extra+b" >>\nstream\n"+data+b"\nendstream"
    obj(b"") # catalog
    obj(b"") # pages
    obj(b"") # page
    font = obj("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")
    text = b"BT /F1 17 Tf 48 790 Td (FIKTIVES TESTFORMULAR - NICHT AMTLICH) Tj ET\n"
    text += b"BT /F1 14 Tf 48 759 Td ("+esc(title)+b") Tj ET\n"
    widgets=[]
    for i,(code,pdf_name,label,key) in enumerate(mapping):
        y=705-i*44
        val=esc(values.get(code,""))
        text+=f"BT /F1 11 Tf 48 {y+23} Td (".encode()+esc(label)+b") Tj ET\n"
        appearance=obj(stream(b"q 0.95 0.97 1 rg 0 0 490 20 re f 0 G 0 0 490 20 re S BT /F1 12 Tf 4 5 Td ("+val+b") Tj ET Q",
                          f"/Type /XObject /Subtype /Form /BBox [0 0 490 20] /Resources << /Font << /F1 {font} 0 R >> >>".encode()))
        widgets.append(obj(f"<< /Type /Annot /Subtype /Widget /FT /Tx /T (".encode()+esc(pdf_name)+b") /V ("+val+
                           f") /Rect [48 {y} 538 {y+20}] /P 3 0 R /F 4 /DA (/F1 12 Tf 0 g) /AP << /N {appearance} 0 R >> >>".encode()))
    refs=" ".join(f"{n} 0 R" for n in widgets)
    image_resources=""
    if marker is not None:
        # Fixed fictitious raster marker only; no real autograph passed to this renderer.
        import zlib
        w,h,rgb=marker
        img=obj(stream(zlib.compress(rgb),f"/Type /XObject /Subtype /Image /Width {w} /Height {h} /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode".encode()))
        image_resources=f"/XObject << /Mark {img} 0 R >>"
        text+=b"BT /F1 11 Tf 48 350 Td (TESTMARKIERUNG - KEINE UNTERSCHRIFT) Tj ET\nq 180 0 0 48 48 290 cm /Mark Do Q\n"
    content=obj(stream(text))
    objs[0]=f"<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [{refs}] /DR << /Font << /F1 {font} 0 R >> >> /DA (/F1 12 Tf 0 g) /NeedAppearances false >> >>".encode()
    objs[1]=b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>"
    objs[2]=f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 {font} 0 R >> {image_resources} >> /Contents {content} 0 R /Annots [{refs}] >>".encode()
    out=bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n"); offsets=[0]
    for i,o in enumerate(objs,1):
        offsets.append(len(out)); out+=f"{i} 0 obj\n".encode()+o+b"\nendobj\n"
    xref=len(out); out+=f"xref\n0 {len(offsets)}\n0000000000 65535 f \n".encode()
    for off in offsets[1:]:out+=f"{off:010d} 00000 n \n".encode()
    out+=f"trailer\n<< /Size {len(offsets)} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode()
    return bytes(out)
