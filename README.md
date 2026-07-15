# Typograf

Render SAP Business One documents to PDF through their Crystal Reports layouts - in Docker, on Linux, without Windows.

> [!IMPORTANT]
> **This is an installer only, not open-source software.**
> The container image is proprietary and requires a commercial license from BizCode.
> This repository contains only the deployment scripts.
>
> **Interested?** Contact us at **info@bizcode.pl** to discuss licensing and pricing.
>
> [www.bizcode.pl](https://www.bizcode.pl)

## What it does

You pass an object type and a document key, Typograf returns the finished document (PDF, RTF, DOC or XLS), rendered by the Crystal Reports layout straight from your SAP Business One database.

```
GET /api/v1/documents/{objType}/{docEntry}/pdf
```

Works with both Microsoft SQL Server and SAP HANA.

## Quick Start

```bash
git clone https://github.com/BizCode-Sp-z-o-o/typograf.git
cd typograf
chmod +x install.sh ctl.sh
./install.sh
```

The installer guides you through configuration and starts the service.
On Ubuntu/Debian, Docker is installed automatically if not present.
You will need ACR credentials provided by BizCode with your license.

## Requirements

- **Linux** (Ubuntu 22.04+ or Debian 12+ recommended)
- Docker Engine 24+ and Docker Compose v2 (installed automatically on Ubuntu/Debian)
- ACR credentials (provided by BizCode)
- Network access from the container to your SAP Business One database (SQL Server port 1433 or HANA port 3xx15)
- A database login - a dedicated read-only account is strongly recommended

## Usage

Every call except `/health` requires the `X-API-Key` header.

```bash
# invoice (objType 13), DocEntry 4796, default layout
curl -H "X-API-Key: YOUR_KEY" -o invoice.pdf \
  "http://localhost:8080/api/v1/documents/13/4796/pdf"

# a specific layout, or another format
curl -H "X-API-Key: YOUR_KEY" -o invoice.pdf \
  "http://localhost:8080/api/v1/documents/13/4796/pdf?layout=INV20024&format=pdf"

# list the layouts available for a document type
curl -H "X-API-Key: YOUR_KEY" "http://localhost:8080/api/v1/layouts?objType=13"
```

Interactive API documentation: `http://localhost:8080/swagger-ui.html`

## Fonts (faithful print layout)

B1 layouts mostly use Tahoma and Arial. Without the original fonts the service renders with substitutes - it works, but the layout may shift slightly (different glyph widths). For a 1:1 print, copy the fonts from your Windows machine (which your SAP installation already requires) into the `./fonts` directory:

```
cp /path/to/tahoma.ttf ./fonts/     # then: ./ctl.sh restart
```

Minimum: `tahoma.ttf`, `tahomabd.ttf`, `arial*.ttf`, `times*.ttf`. An empty directory means substitutes are used. The startup log shows how many client fonts were loaded.

Your fonts stay on your infrastructure - they are never bundled in the image.

## Layout files (databases without RDOC access)

If your database user only has grants to the document tables (OINV, INV1...) and cannot read `RDOC`, drop the `.rpt` layout file into the `./reports` directory:

- `13.rpt` - default layout for a document type (used when no `layout` is given)
- `INV20024.rpt` - a specific layout (used when calling `?layout=INV20024`)

When the file is present, the service renders from it and does not query the database for the layout.

## Management

```bash
./ctl.sh start     # Start the service
./ctl.sh stop      # Stop the service
./ctl.sh restart   # Restart (reloads fonts)
./ctl.sh status    # Show status
./ctl.sh logs      # View logs
./ctl.sh update    # Pull the latest image and restart
```

## License

Proprietary - BizCode Sp. z o.o. All rights reserved.

This software is not open-source. Unauthorized use, copying, or distribution is prohibited.
Contact **info@bizcode.pl** for licensing.
