# TalentHub 💼

**A Decentralized Professional Networking and Skill Showcase Platform on Stacks**

TalentHub is a blockchain-powered platform that enables professionals to showcase their skills, connect with opportunities, and monetize their expertise through direct compensation. Built on the Stacks blockchain using Clarity smart contracts, TalentHub creates a transparent, decentralized ecosystem for the professional services community.

## Features

### 🎯 For Professionals
- **Professional Registration**: Create detailed profiles with career summaries and expertise areas
- **Skill Showcase**: Display professional skills with comprehensive descriptions
- **Expertise System**: Build expertise scores through community engagement and earnings
- **Direct Monetization**: Receive payments directly from clients for services
- **Network Building**: Connect with other professionals and expand your network

### 💼 For Clients
- **Talent Discovery**: Browse and discover skilled professionals
- **Professional Connections**: Follow top professionals to track their work
- **Skill Endorsements**: Endorse professionals' skills to build their credibility
- **Direct Hiring**: Contract professionals through direct STX payments
- **Network Engagement**: Build relationships within the professional community

### 📊 Platform Features
- **Decentralized Governance**: No central authority controls the platform
- **Transparent Metrics**: All transactions and interactions recorded on-chain
- **Expertise Scoring**: Algorithm-based professional expertise calculation
- **Payment Tracking**: Complete history of professional earnings and client payments

## Smart Contract Overview

### Core Data Structures

**Professional Profiles**
- Professional name and career summary
- Expertise score and verification status
- Network statistics (skills, connections, following)
- Registration timestamp

**Skill Showcase**
- Professional information and skill descriptions
- Community engagement metrics (endorsements, views)
- Compensation totals and publication date
- Featured/highlighted status

**Professional Network**
- Follower-to-professional connection relationships
- Connection timestamps for analytics

**Analytics & Metrics**
- Earnings history (received and paid)
- Balance snapshot tracking
- Platform activity duration
- Comprehensive professional performance data

### Key Functions

#### Professional Functions
- `register-professional`: Join the TalentHub platform
- `showcase-skill`: Display new skills in your portfolio
- `connect-with-professional`: Follow other professionals for updates

#### Client Functions
- `endorse-skill`: Endorse professionals' skills
- `hire-professional`: Send STX payments to contract services

#### Read-Only Functions
- `get-professional-profile`: Retrieve professional information
- `get-skill`: Fetch skill showcase details
- `get-professional-analytics`: Access performance data
- `is-connected`: Check connection status
- `has-endorsed-skill`: Verify endorsement status

## Getting Started

### Prerequisites
- Stacks wallet (Leather, Xverse, or similar)
- STX tokens for transactions and payments
- Understanding of Clarity smart contracts

### Professional Registration
1. Call `register-professional` with your name and career summary
2. Your profile will be created with initial metrics
3. Start showcasing skills to build expertise

### Showcasing Skills
1. Use `showcase-skill` with detailed skill descriptions
2. Your skill gets a unique ID and is added to the showcase
3. Clients can now endorse and hire you for your expertise

### Hiring Professionals
1. Browse skills using `get-skill`
2. Endorse impressive skills with `endorse-skill`
3. Hire professionals directly using `hire-professional`

## Contract Architecture

The smart contract uses several interconnected data maps:

- **professional-profiles**: Core professional information and statistics
- **skill-showcase**: Individual skill data and metrics
- **professional-network**: Connection relationships
- **skill-endorsements**: User endorsement tracking
- **skill-compensation**: Payment records
- **professional-analytics**: Comprehensive analytics and performance data

## Expertise System

Professional expertise is calculated based on:
- Number of showcased skills (×10 points each)
- Connection count (×5 points each)
- Total earnings received (1 point per STX)
- STX wallet balance contribution
- Platform activity duration bonus

## Security & Error Handling

The contract includes comprehensive error handling:
- `err-owner-only`: Owner-restricted functions
- `err-not-found`: Missing data validation
- `err-unauthorized`: Permission checks
- `err-invalid-input`: Input validation
- `err-already-exists`: Duplicate prevention
