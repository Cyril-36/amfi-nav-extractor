# AMFI NAV Data Extractor

A robust shell script that extracts Scheme Name and Net Asset Value data from AMFI India's official NAV database and exports to TSV and JSON formats. Built for data engineering and financial analysis workflows.

## Features

- **Live Data Extraction**: Fetches real-time data from AMFI India's official NAV database
- **Multiple Output Formats**: Supports TSV (for analysis) and JSON (for APIs/applications)
- **Data Validation**: Comprehensive cleaning and validation of extracted data
- **Error Handling**: Robust error handling with retries and detailed logging
- **Professional CLI**: Command-line interface with configurable options
- **Unix/Linux Optimized**: POSIX-compatible shell script with advanced text processing

## Quick Start

```bash
# Make script executable
chmod +x amfi_nav_extractor.sh

# Basic usage - creates amfi_nav_data.tsv
./amfi_nav_extractor.sh

# Create JSON format
./amfi_nav_extractor.sh -f json

# Create both TSV and JSON with custom filename
./amfi_nav_extractor.sh -o mutual_funds -f both
```

## Installation

1. **Clone the repository:**
```bash
git clone https://github.com/Cyril-36/amfi-nav-extractor.git
cd amfi-nav-extractor
```

2. **Make script executable:**
```bash
chmod +x amfi_nav_extractor.sh
```

3. **Required dependencies:**
   - `curl` (for data download)
   - `awk` (for data processing)
   - `python3` (optional, for JSON validation)

## Usage

### Command Line Options

```bash
./amfi_nav_extractor.sh [OPTIONS]

OPTIONS:
    -o, --output    Output filename (without extension, default: amfi_nav_data)
    -f, --format    Output format: tsv, json, both (default: tsv)
    -h, --help      Show help message
    -v, --verbose   Enable verbose logging
```

### Examples

```bash
# Basic extraction to TSV
./amfi_nav_extractor.sh

# Custom output filename
./amfi_nav_extractor.sh -o nav_data_2024

# JSON format only
./amfi_nav_extractor.sh -f json

# Both formats with custom name
./amfi_nav_extractor.sh -o schemes -f both

# Verbose logging
./amfi_nav_extractor.sh -v -f both
```

## Output Formats

### TSV Format (`schemes.tsv`)
```tsv
Scheme Name	Net Asset Value
Aditya Birla Sun Life Equity Fund - Growth	485.23
HDFC Equity Fund - Growth	712.45
ICICI Prudential Bluechip Fund - Growth	58.67
```

### JSON Format (`schemes.json`)
```json
{
  "metadata": {
    "source": "AMFI India",
    "url": "https://www.amfiindia.com/spages/NAVAll.txt",
    "extracted_at": "2024-09-09T15:30:45Z",
    "total_schemes": 1250
  },
  "schemes": [
    {
      "scheme_name": "Aditya Birla Sun Life Equity Fund - Growth",
      "nav": 485.23,
      "scheme_code": "100123"
    },
    {
      "scheme_name": "HDFC Equity Fund - Growth", 
      "nav": 712.45,
      "scheme_code": "100456"
    }
  ],
  "total_count": 1250
}
```

## Data Processing Pipeline

1. **Download**: Fetches live data from AMFI's official NAV database
2. **Parse**: Processes semicolon-delimited format with AWK
3. **Clean**: Removes invalid entries, empty values, and header rows
4. **Validate**: Ensures data quality and consistency
5. **Export**: Generates TSV and/or JSON output files
6. **Log**: Creates detailed extraction logs for monitoring

## Technical Details

### Data Source
- **URL**: `https://www.amfiindia.com/spages/NAVAll.txt`
- **Format**: Semicolon-delimited text file
- **Update Frequency**: Daily (business days)
- **Columns**: Scheme Code, ISIN, Scheme Name, NAV, Prices, Date

### Processing Features
- **Error Recovery**: Automatic retries with exponential backoff
- **Data Cleaning**: Removes whitespace, invalid characters, and empty records
- **Format Validation**: Validates numeric NAV values and scheme names
- **Memory Efficient**: Streams processing for large datasets (2000+ schemes)

### Performance
- **Processing Speed**: ~2-3 seconds for full dataset
- **Memory Usage**: <10MB during processing
- **File Size**: ~150KB TSV, ~400KB JSON (typical)

## File Structure

```
amfi-nav-extractor/
├── amfi_nav_extractor.sh    # Main extraction script
├── README.md               # Documentation
├── .gitignore             # Git ignore rules
├── examples/              # Sample output files
│   ├── sample_output.tsv
│   └── sample_output.json
└── logs/                  # Generated log files (ignored by git)
    └── extraction.log
```

## Error Handling

The script includes comprehensive error handling:

- **Network Issues**: Automatic retries with delays
- **Data Validation**: Skips malformed or incomplete records
- **File Permissions**: Checks write permissions before processing
- **JSON Validation**: Optional validation using Python's json.tool

## Logging

Detailed logging tracks the entire extraction process:

```
[2024-09-09 15:30:42] [INFO] Starting extraction with output: nav_data, format: both
[2024-09-09 15:30:43] [INFO] Fetching data from https://www.amfiindia.com/spages/NAVAll.txt
[2024-09-09 15:30:44] [INFO] Data downloaded successfully
[2024-09-09 15:30:45] [INFO] TSV file created with 1247 entries
[2024-09-09 15:30:45] [INFO] JSON file created with 1247 entries
[2024-09-09 15:30:45] [INFO] Extraction process completed
```

## Use Cases

### Data Analysis
- Financial research and portfolio analysis
- Mutual fund performance tracking
- Market trend analysis with Excel/Google Sheets

### Application Integration  
- REST API data feeds
- Financial dashboard backends
- Automated reporting systems

### Data Engineering
- ETL pipeline integration
- Data warehouse population
- Real-time financial data processing

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Test your changes thoroughly
4. Commit your changes (`git commit -am 'Add new feature'`)
5. Push to the branch (`git push origin feature/improvement`)
6. Create a Pull Request

## Requirements

- **Shell**: Bash 4.0+ or POSIX-compatible shell
- **Tools**: curl, awk, grep, sed (standard Unix tools)
- **Optional**: python3 (for JSON validation)

## License

This project is open source and available under the [MIT License](LICENSE).

## Author

**Chaitanya Pudota**
- GitHub: [@Cyril-36](https://github.com/Cyril-36)
- LinkedIn: [chaitanya-pudota](https://linkedin.com/in/chaitanya-pudota)
- Email: cyrilchaitanya@gmail.com

## Acknowledgments

- Data source: [AMFI India](https://www.amfiindia.com/) for providing public NAV data
- Built for data engineering and financial analysis workflows

---

*This tool demonstrates shell scripting, data processing, and Unix/Linux system administration skills for data engineering applications.*
