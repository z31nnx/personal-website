# Red Bloom
<p align="center">
  <img src="./frontend/assets/images/bug_banner.jpg" alt="Red Bloom banner" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/github/actions/workflow/status/z31nnx/personal-website/ci.yml?branch=main&label=Terraform%20CI" alt="Terraform CI" />
  <img src="https://img.shields.io/badge/IaC-Terraform-7B42BC" alt="IaC Terraform" />
  <img src="https://img.shields.io/badge/JavaScript-ES6-F7DF1E?logo=javascript&logoColor=000000" alt="JavaScript" />
  <img src="https://img.shields.io/badge/CSS3-Styling-1572B6?logo=css3&logoColor=ffffff" alt="CSS3" />
  <img src="https://img.shields.io/badge/HTML5-Markup-E34F26?logo=html5&logoColor=ffffff" alt="HTML5" />
  <img src="https://img.shields.io/badge/Status-Live-green" alt="Status Live" />
</p>

# Overview

**Red Bloom** is my personal portfolio website, built to reflect both sides of my work:  
my technical progression in cloud computing and cybersecurity, and my creative identity as an artist.

The site is themed around the **spider lily**, with a visual language centered on **black** and **crimson red**, which is where the name **Red Bloom** comes from. I wanted it to feel vivid, intentional, and creative, not just as a portfolio, but as an extension of how I want my work to be presented.

### Site link: [z31nnx.com](https://z31nnx.com)

# Architecture Diagram
<p align="center">
  <img src="./diagrams/site-diagram.jpg" alt="Red Bloom site architecture diagram" width="100%" />
</p>

## Capabilities & Features

- Route 53 for custom DNS routing
- SSL/TLS with ACM for HTTPS
- CloudFront for global content distribution
- Central S3 origin for static website hosting
- AWS WAF for Layer 7 protection using 4 AWS managed rule groups:
  - `AWSManagedRulesCommonRuleSet`
  - `AWSManagedRulesKnownBadInputsRuleSet`
  - `AWSManagedRulesAmazonIpReputationList`
  - `AWSManagedRulesBotControlRuleSet`
- Origin Access Control (OAC) to secure the S3 bucket origin
- Frontend stack:
  - HTML
  - CSS
  - JavaScript

## Deployment Approach

The live frontend was manually deployed to take advantage of AWS's free plan flat-rate pricing for CloudFront, making it the most cost-efficient option for production.

Although the live site was deployed manually, I also built and tested the same architecture using Terraform in a sandbox environment for automation, repeatability, and validation. The Terraform code in this repository represents the same infrastructure design I would use for a fully codified deployment path.

Route 53 DNS is intentionally not included in the Terraform stack for this project. Since I manage the domain separately, DNS remains outside the current automation scope. In a more generalized production setup, it would still be common and recommended to include dedicated Route 53 modules and record management in IaC.

## Art & Visual Direction

All artwork used throughout this project is my own. Each piece was digitally illustrated in **Procreate on iPad Pro**.

I wanted this portfolio to combine both my technical and artistic sides into one cohesive presentation. The visual direction is inspired by the **spider lily**, supported by a palette of **black** and **red** to keep the site visually consistent with the Red Bloom identity.

## Terraform CI

This project includes a Terraform CI workflow to support infrastructure validation and consistency.

Checks include:

- Terraform formatting validation
- Terraform initialization
- Terraform validation
- TFLint checks

## Future Improvements

- Expanded front-end asset automation
- Optional DNS module support for a fully codified Route 53 workflow
- Continued refinement of the portfolio as both a technical and creative archive