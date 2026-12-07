import type { Meta, StoryObj } from '@storybook/react-vite';
import { PhaseRow } from './PhaseRow';

const meta = {
  title: 'Components/PhaseRow',
  component: PhaseRow,
  tags: ['autodocs'],
} satisfies Meta<typeof PhaseRow>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
